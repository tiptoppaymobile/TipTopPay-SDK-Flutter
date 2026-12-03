#
# To learn more about a Podspec see http://guides.cocoapods.org/syntax/podspec.html.
# Run `pod lib lint tiptoppay_sdk.podspec` to validate before publishing.
#
Pod::Spec.new do |s|
  s.name             = 'tiptoppay_sdk'
  s.version          = '2.0.0'
  s.summary          = 'TipTopPay payments plugin for Flutter: card cryptogram, 3-D Secure and Apple Pay.'
  s.description      = <<-DESC
iOS implementation of the tiptoppay_sdk Flutter plugin. Creates card payment cryptograms,
shows the 3-D Secure dialog and requests Apple Pay payment tokens for TipTopPay.
                       DESC
  s.homepage         = 'https://github.com/tiptoppaymobile/TipTopPay-SDK-Flutter'
  s.license          = { :type => 'MIT', :file => '../LICENSE' }
  s.author           = 'TipTopPay'
  s.source           = { :path => '.' }
  s.source_files     = 'tiptoppay_sdk/Sources/tiptoppay_sdk/**/*.swift'
  s.dependency 'Flutter'
  s.platform         = :ios, '13.0'

  # Flutter.framework does not contain a i386 slice.
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
  s.swift_version    = '5.0'
end
