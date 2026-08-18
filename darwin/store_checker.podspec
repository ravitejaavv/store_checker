#
# To learn more about a Podspec see http://guides.cocoapods.org/syntax/podspec.html.
# Run `pod lib lint store_checker.podspec` to validate before publishing.
#
Pod::Spec.new do |s|
  s.name             = 'store_checker'
  s.version          = '1.8.0'
  s.summary          = 'Flutter plugin to find the origin of currently installed apk/ipa.'
  s.description      = <<-DESC
This flutter plugin is useful to find the origin of currently installed apk/ipa.
                       DESC
  s.homepage         = 'https://github.com/ravitejaavv/store_checker'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'Your Company' => 'email@example.com' }
  s.source           = { :path => '.' }
  s.source_files     = 'store_checker/Sources/**/*.swift'
  s.dependency 'Flutter'
  s.platform = :ios, '13.0'

  s.osx.deployment_target = '10.15'
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES' }
  s.swift_version = '5.0'
end
