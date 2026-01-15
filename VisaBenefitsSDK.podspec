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
    'Sources/VisaBenefitsSDK/**/*.{h,m,swift}', # Added .swift here to capture the bridge/wrappers
    'Sources/BookingBashSDK/**/*.swift',
    'Sources/Vendor/**/*.swift'
  ]

  s.exclude_files = [
    'Sources/VisaBenefitsSDK/*.podspec',
    'Sources/VisaBenefitsSDK/LICENSE',
    'Sources/**/Example/**/*',
    'Sources/**/SUINavigationTest/**/*',
    'Sources/**/Package.swift',
    '**/node_modules/**/*',  
    
    # 2. Block Build Artifacts
    '**/build/**/*',
    '**/*.xcodeproj/**/*',
    '**/*.xcworkspace/**/*',
    
    # 3. Block Package Managers
    '**/Package.swift',
    '**/*.podspec'
  ]

  # -----------------------------------------------------------
  # 2. RESOURCES
  # -----------------------------------------------------------
  s.resources = [
    'Sources/BookingBashSDK/Resources/**/*',
    'Sources/BookingBashSDK/Token.plist',
    'Sources/VisaBenefitsSDK/Fuse.rb'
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
  s.dependency 'CocoaLumberjack'
  
  # ✅ NEW: Replaces SVGKit. Handles SVG rendering/caching.
  s.dependency 'SDWebImageSVGCoder'

  s.frameworks = 'UIKit', 'SwiftUI', 'Foundation'

  # -----------------------------------------------------------
  # 5. BUILD CONFIGURATION
  # -----------------------------------------------------------
  s.pod_target_xcconfig = {
    'DEFINES_MODULE' => 'YES',
    'SWIFT_COMPILATION_MODE' => 'wholemodule',
    
    # ✅ Search Paths: Removed 'FRAMEWORK_SEARCH_PATHS' as we deleted the folder.
    # kept HEADER_SEARCH_PATHS just in case internal imports need it.
    'HEADER_SEARCH_PATHS' => '"${PODS_TARGET_SRCROOT}/Sources/VisaBenefitsSDK"',
    
    'OTHER_LDFLAGS' => '-ObjC -all_load'
  }
end
