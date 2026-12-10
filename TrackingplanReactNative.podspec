require "json"

package = JSON.parse(File.read(File.join(__dir__, "package.json")))

Pod::Spec.new do |s|
  s.name         = "TrackingplanReactNative"
  s.version      = package["version"]
  s.summary      = package["description"]
  s.homepage     = package["homepage"]
  s.license      = package["license"]
  s.authors      = package["author"]

  s.platforms    = { :ios => min_ios_version_supported }
  s.source       = { :git => "https://github.com/trackingplan/trackingplan-react-native.git", :tag => "#{s.version}" }

  s.source_files = "ios/**/*.{h,m,mm,cpp,swift}"
  s.private_header_files = "ios/**/*.h"

  # The iOS SDK is distributed only through Swift Package Manager; React Native
  # adds the package to the Pods project through spm_dependency (0.75+).
  unless defined?(spm_dependency)
    raise Pod::Informative, "TrackingplanReactNative requires React Native 0.75 or later, " \
      "which can install the Trackingplan iOS SDK through Swift Package Manager."
  end
  ios_sdk_version = package["trackingplan"]["iosVersion"]
  spm_dependency(s,
    url: "https://github.com/trackingplan/trackingplan-ios.git",
    requirement: { kind: "exactVersion", version: ios_sdk_version },
    products: ["Trackingplan"]
  )
  # spm_dependency leaves no trace in the spec, so without this setting a new iosVersion would
  # not change the Podfile.lock checksum, and neither `pod install` checks nor the CI Pods cache
  # would notice it.
  s.pod_target_xcconfig = { "TRACKINGPLAN_IOS_SDK_VERSION" => ios_sdk_version }
  # Xcode stages the iOS SDK's TrackingplanShared.xcframework signature both for the Swift package
  # and for this pod, and Archive then fails copying the second one into the archive's Signatures
  # folder ("an item with the same name already exists"). Removing this pod's copy leaves one.
  s.script_phases = [{
    name: "[Trackingplan] Remove duplicate TrackingplanShared signature",
    script: 'rm -f "${CONFIGURATION_BUILD_DIR}"/TrackingplanShared.xcframework-*.signature',
    execution_position: :after_compile,
    always_out_of_date: "1",
  }]

  install_modules_dependencies(s)
end
