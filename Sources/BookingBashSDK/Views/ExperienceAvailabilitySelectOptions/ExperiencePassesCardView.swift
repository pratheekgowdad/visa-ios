import Foundation
#if canImport(SUINavigation)
import SUINavigation
#endif
import SwiftUI

struct ExperiencePassesCardView: View {
    var package: BookingPackage
    var model: ExperienceDetailModel
    @State private var shouldNavigate: Bool = false
    @ObservedObject var viewModel: ExperienceAvailabilitySelectOptionsViewModel
    @ObservedObject var experienceDetailViewModel: ExperienceDetailViewModel

    let productCode: String
    let currency: String?
    let subActivityCode: String
    let uid: String
    let availabilityKey: String

    let gridLayout = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible())
    ]

    private var validTimes: [String] {
        package.times.filter { !$0.trimmingCharacters(in: CharacterSet.whitespacesAndNewlines).isEmpty }
    }

    // MARK: - Fare Summary Computation (Updated)
    private var detailedFareSummary: (items: [FareSummaryItem], discount: Double?, total: Double, currency: String) {
        guard let price = viewModel.response?.data?.result?.first?.rates.first?.price else {
            return ([], nil, 0, "")
        }
        var items: [FareSummaryItem] = []
        let currency = price.currency
        var total: Double = 0
        for ageItem in price.pricePerAge {
            let type: String
            switch ageItem.bandId.uppercased() {
            case "ADULT":
                type = ageItem.count == 1 ? "Adult" : "Adults"
            case "CHILD":
                type = ageItem.count == 1 ? "Child" : "Children"
            case "INFANT":
                type = ageItem.count == 1 ? "Infant" : "Infants"
            case "CUSTOM":
                type = "Custom"
            default:
                type = ageItem.count == 1 ? ageItem.bandId.capitalized : ageItem.bandId.capitalized + "s"
            }
            let formattedPerPriceTraveller = String(format: "%.2f", ageItem.perPriceTraveller)
            let formattedBandTotal = String(format: "%.2f", ageItem.bandTotal)
            let label = "\(ageItem.count) \(type) x \(currency) \(formattedPerPriceTraveller)"
            let value = "\(currency) \(formattedBandTotal)"
            items.append(FareSummaryItem(label: label, value: value))
            total += ageItem.bandTotal
            
        }
        // Discount row
        var discount: Double? = nil
        if let strikeout = price.strikeout, strikeout.totalAmount > price.totalAmount {
            discount = strikeout.savingAmount
        }
        return (items, discount, price.totalAmount, currency)
       
    }

    // MARK: - Title Header View
    @ViewBuilder
    private var titleHeaderView: some View {
        HStack {
            Text(package.title)
                .font(.custom(Constants.Font.openSansBold, size: 12))
                .foregroundColor(Color(hex: Constants.HexColors.blackStrong))
            Spacer()
            if !package.isExpanded,
               let arrow = ImageLoader.bundleImage(named: Constants.Icons.arrowDown) {
                arrow
                    .resizable()
                    .frame(width: 20, height: 20)
                    .foregroundColor(Color(hex: Constants.HexColors.primary))
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            viewModel.toggleExpansion(for: package)
        }
    }

    // MARK: - Info Items View
    @ViewBuilder
    private var infoItemsView: some View {
        let visibleItems = package.isInfoExpanded ? package.infoItems : Array(package.infoItems.prefix(2))
        let leftColumn = visibleItems.enumerated().filter { $0.offset % 2 == 0 }.map { $0.element }
        let rightColumn = visibleItems.enumerated().filter { $0.offset % 2 != 0 }.map { $0.element }

        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 8) {
                ForEach(leftColumn) { item in
                    Label(item.title, systemImage: item.icon)
                        .font(.custom(Constants.Font.openSansSemiBold, size: 12))
                        .foregroundColor(Color(hex: Constants.HexColors.neutral))
                }
            }

            Spacer()

            VStack(alignment: .leading, spacing: 8) {
                ForEach(rightColumn) { item in
                    Label(item.title, systemImage: item.icon)
                        .font(.custom(Constants.Font.openSansSemiBold, size: 12))
                        .foregroundColor(Color(hex: Constants.HexColors.neutral))
                }
            }
        }

        // MARK: - More / Less info toggle
        if !package.infoItems.isEmpty {
            Text(package.isInfoExpanded ? Constants.ExperiencePassesCardViewConstants.lessInfo : Constants.ExperiencePassesCardViewConstants.moreInfo)
                .font(.custom(Constants.Font.openSansSemiBold, size: 12))
                .foregroundColor(Color(hex: Constants.HexColors.primary))
                .padding(.top, 8)
                .onTapGesture {
                    viewModel.toggleInfo(for: package)
                }
        }
    }

    // MARK: - Time Grid View
    @ViewBuilder
    private var timeGridView: some View {
        if !validTimes.isEmpty {
            LazyVGrid(columns: gridLayout, spacing: 8) {
                ForEach(validTimes, id: \.self) { time in
                    timeButton(for: time)
                }
            }
            .padding(.top, 12)
        }
    }

    // MARK: - Time Button
    @ViewBuilder
    private func timeButton(for time: String) -> some View {
        let isSelected = package.selectedTime == time
        Button(action: {
            viewModel.selectTime(time, for: package)
        }) {
            Text(time)
                .font(.custom(Constants.Font.openSansSemiBold, size: 12))
                .foregroundColor(
                    isSelected
                    ? Color(hex: Constants.HexColors.primary)
                    : Color(hex: Constants.HexColors.neutral)
                )
                .frame(maxWidth: .infinity)
                .frame(height: 34)
                .background(isSelected ? Color(hex: Constants.HexColors.bgPremierWeak) : Color.white)
                .cornerRadius(4)
                .overlay(
                    RoundedRectangle(cornerRadius: 4)
                        .stroke(
                            isSelected
                            ? Color(hex: Constants.HexColors.primary)
                            : Color(hex: Constants.HexColors.neutralWeak),
                            lineWidth: 1
                        )
                )
        }
    }

    // MARK: - Fare Summary View
    @ViewBuilder
    private var fareSummaryView: some View {
        let summary = detailedFareSummary
        VStack(alignment: .leading, spacing: 8) {
            Text(Constants.ExperiencePassesCardViewConstants.fareSummary)
                .font(.custom(Constants.Font.openSansBold, size: 14))
                .foregroundColor(Color(hex: Constants.HexColors.blackStrong))
                .padding(.bottom, 2)
            ForEach(summary.items) { item in
                HStack {
                    Text(item.label)
                        .font(.custom(Constants.Font.openSansRegular, size: 13))
                        .foregroundColor(Color(hex: Constants.HexColors.blackStrong))
                    Spacer()
                    Text(item.value)
                        .font(.custom(Constants.Font.openSansRegular, size: 13))
                        .foregroundColor(Color(hex: Constants.HexColors.blackStrong))
                }
            }
            discountRow(summary: summary)
            Divider()
            totalRow(summary: summary)
            Text(Constants.ExperiencePassesCardViewConstants.pricesInclusiveOfTaxes)
                .font(.custom(Constants.Font.openSansRegular, size: 12))
                .foregroundColor(Color(hex: Constants.HexColors.neutral))
                .padding(.top, 2)
        }
        .padding(.top, 16)
    }

    // MARK: - Discount Row
    @ViewBuilder
    private func discountRow(summary: (items: [FareSummaryItem], discount: Double?, total: Double, currency: String)) -> some View {
        let discountText = "- \(summary.currency) \(String(format: "%.2f", summary.discount ?? 0.0))"
        HStack {
            Text(Constants.ExperiencePassesCardViewConstants.discount)
                .font(.custom(Constants.Font.openSansRegular, size: 13))
                .foregroundColor(Color(hex: Constants.HexColors.blackStrong))
            Spacer()
            Text(discountText)
                .font(.custom(Constants.Font.openSansSemiBold, size: 13))
                .foregroundColor(Color(hex: "#2ECC40"))
        }
    }

    // MARK: - Total Row
    @ViewBuilder
    private func totalRow(summary: (items: [FareSummaryItem], discount: Double?, total: Double, currency: String)) -> some View {
        let totalText = "\(summary.currency) \(String(format: "%.2f", summary.total))"
        HStack {
            Text(Constants.ExperiencePassesCardViewConstants.total)
                .font(.custom(Constants.Font.openSansBold, size: 15))
                .foregroundColor(Color(hex: Constants.HexColors.blackStrong))
            Spacer()
            Text(totalText)
                .font(.custom(Constants.Font.openSansBold, size: 15))
                .foregroundColor(Color(hex: Constants.HexColors.blackStrong))
        }
    }

    // MARK: - Book Button View
    @ViewBuilder
    private var bookButtonView: some View {
        if !package.totalAmount.isEmpty {
            Button(action: {
                shouldNavigate = true
            }) {
                Text(Constants.ExperiencePassesCardViewConstants.bookThisExperience)
                    .font(.custom(Constants.Font.openSansBold, size: 12))
                    .foregroundColor(.white)
                    .frame(height: 42)
                    .frame(maxWidth: .infinity)
                    .background(Color(hex: Constants.HexColors.primary))
                    .cornerRadius(4)
            }
            .padding(.top, 16)
        }
    }

    // MARK: - Card Background
    @ViewBuilder
    private var cardBackground: some View {
        let isExpanded = package.isExpanded
        let strokeColor = isExpanded ? Color(hex: Constants.HexColors.primary) : Color(hex: Constants.HexColors.neutralWeak)
        let strokeStyle = isExpanded ? StrokeStyle(lineWidth: 1, dash: [3]) : StrokeStyle(lineWidth: 1)
        let bgColor = isExpanded ? Color(hex: Constants.HexColors.surfaceWeakest) : Color.white

        RoundedRectangle(cornerRadius: 16)
            .stroke(strokeColor, style: strokeStyle)
            .background(bgColor.cornerRadius(12))
    }

    // MARK: - Expanded Content View
    @ViewBuilder
    private var expandedContentView: some View {
        VStack(alignment: .leading, spacing: 0) {
            infoItemsView
            timeGridView
            fareSummaryView
            bookButtonView
        }
        .transition(.opacity.combined(with: .scale(scale: 0.95)))
        .animation(.easeInOut(duration: 0.25), value: package.isExpanded)
    }

    // MARK: - Navigation Destination View
    @ViewBuilder
    private var navigationDestination: some View {
        ExperienceCheckoutView(
            checkoutViewModel: ExperienceCheckoutViewModel(productId: productCode),
            experienceDetailViewModel: experienceDetailViewModel,
            availabilityViewModel: viewModel,
            package: package,
            model: model,
            productCode: productCode,
            currency: currency ?? "",
            subActivityCode: subActivityCode,
            uid: uid,
            availabilityKey: availabilityKey,
            selectedTime: package.selectedTime ?? ""
        )
    }

    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 14) {
                titleHeaderView
                if package.isExpanded {
                    expandedContentView
                }
            }
            .padding(16)
            .background(cardBackground)
        }
        .onAppear {
            if package.selectedTime == nil, let first = validTimes.first {
                viewModel.selectTime(first, for: package)
            }
        }
        .navigation(isActive: $shouldNavigate, id: Constants.NavigationId.experienceCheckoutView) {
            navigationDestination
        }
    }
}

// MARK: - Fare Summary Item
struct FareSummaryItem: Identifiable {
    let id = UUID()
    let label: String
    let value: String
}
