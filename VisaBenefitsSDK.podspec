Pod::Spec.new do |s|
  s.name             = 'VisaBenefitsSDK'
  s.version          = '1.0.0'
  s.summary          = 'VisaBenefits SDK for iOS - A comprehensive benefits and booking experience SDK.'

  s.description      = <<-DESC
    VisaBenefitsSDK provides a complete solution for integrating benefits and 
    booking experiences into your iOS application. It includes HyperSDK integration
    for payment processing and BookingBash for travel and experience bookings.
  DESC

  s.homepage         = 'https://github.com/juspay/visa-ios'
  s.license          = { :type => 'MIT', :file => 'LICENSE' }
  s.author           = { 'Juspay' => 'support@juspay.in' }
  s.source           = { :git => 'https://github.com/juspay/visa-ios.git', :tag => s.version.to_s }

  s.ios.deployment_target = '15.0'
  s.swift_version = '5.5'

  # -----------------------------------------------------------
  # 1. SOURCES
  # -----------------------------------------------------------
  s.source_files = [
    'Sources/VisaBenefitsSDK/**/*.{h,m}',
    'Sources/BookingBashSDK/**/*.swift',
    'Sources/Vendor/**/*.swift' # <--- This is too broad, it grabs everything
  ]

  s.exclude_files = [
    'Sources/VisaBenefitsSDK/*.podspec',
    'Sources/VisaBenefitsSDK/*.rb',
    'Sources/VisaBenefitsSDK/LICENSE',
    'Sources/**/Example/**/*',
    'Sources/**/SUINavigationTest/**/*', # Excludes the test folder we just fixed
    'Sources/**/Package.swift'           # ✅ ADD THIS: Ignores all SPM manifest files
  ]

  # -----------------------------------------------------------
  # 2. RESOURCES
  # -----------------------------------------------------------
  s.resources = [
    'Sources/BookingBashSDK/Resources/**/*',
    'Sources/BookingBashSDK/Token.plist',
    'Sources/VisaBenefitsSDK/Fuse.rb',
    # IMPORTANT: Include a dummy MerchantConfig if HyperSDK script crashes during linting
    # 'Sources/BookingBashSDK/Resources/MerchantConfig.txt' 
  ]

  # -----------------------------------------------------------
  # 3. PUBLIC HEADERS
  # -----------------------------------------------------------
  s.public_header_files = 'Sources/VisaBenefitsSDK/**/*.h'

  # -----------------------------------------------------------
  # 4. DEPENDENCIES
  # -----------------------------------------------------------
  s.dependency 'HyperSDK', '~> 2.2.5'
  s.dependency 'SwiftUIIntrospect', '~> 1.3.0'
  s.vendored_frameworks = 'Frameworks/SVGKit.xcframework'
  s.dependency 'CocoaLumberjack'

  s.frameworks = 'UIKit', 'SwiftUI', 'Foundation'

  # -----------------------------------------------------------
  # 5. BUILD CONFIGURATION (THE FIX)
  # -----------------------------------------------------------
  s.pod_target_xcconfig = {
    'DEFINES_MODULE' => 'YES',
    'SWIFT_COMPILATION_MODE' => 'wholemodule',
    
    # FIX: Tells the compiler where to find headers inside the Pod structure
    # This resolves "Could not build Objective-C module" by ensuring imports work
    'HEADER_SEARCH_PATHS' => '"${PODS_TARGET_SRCROOT}/Sources/VisaBenefitsSDK"',

    'FRAMEWORK_SEARCH_PATHS' => '"${PODS_TARGET_SRCROOT}/Frameworks"'
  }
end