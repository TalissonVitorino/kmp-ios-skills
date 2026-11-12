# Regenerates iosApp.xcodeproj (the project is generated, not hand-edited).
# Usage, from this directory (CocoaPods from Homebrew ships the `xcodeproj` gem):
#   GEM_HOME="$(brew --prefix cocoapods)/libexec" "$(brew --prefix ruby)/bin/ruby" generate_xcodeproj.rb
# Edit this script, not the .pbxproj, then re-run and commit both.
require 'fileutils'
require 'xcodeproj'
root = __dir__
path = "#{root}/iosApp.xcodeproj"
FileUtils.rm_rf(path)
proj = Xcodeproj::Project.new(path)
proj.root_object.attributes['LastUpgradeCheck'] = '2700'

app = proj.new_target(:application, 'iosApp', :ios, '17.0')
tests = proj.new_target(:unit_test_bundle, 'iosAppTests', :ios, '17.0')
# The gem links Foundation.framework by an SDK-versioned absolute path; Swift auto-links it.
[app, tests].each { |t| t.frameworks_build_phase.clear }
proj.frameworks_group.clear

app_group = proj.main_group.new_group('iosApp', 'iosApp')
%w[iOSApp.swift ItemListView.swift ItemListObserver.swift Theme.swift].each do |f|
  app.add_file_references([app_group.new_file(f)])
end
test_group = proj.main_group.new_group('iosAppTests', 'iosAppTests')
tests.add_file_references([test_group.new_file('ItemListViewTests.swift')])

fw_search = '$(SRCROOT)/../shared/build/xcode-frameworks/$(CONFIGURATION)/$(SDK_NAME)'
common = {
  'SWIFT_VERSION' => '5.0',
  'ENABLE_USER_SCRIPT_SANDBOXING' => 'NO',
  'FRAMEWORK_SEARCH_PATHS' => fw_search,
  'GENERATE_INFOPLIST_FILE' => 'YES',
  'IPHONEOS_DEPLOYMENT_TARGET' => '17.0',
  'TARGETED_DEVICE_FAMILY' => '1,2',
  'CODE_SIGN_STYLE' => 'Automatic',
  'CODE_SIGNING_ALLOWED' => 'NO',
  'CURRENT_PROJECT_VERSION' => '1',
  'MARKETING_VERSION' => '1.0',
}
app.build_configurations.each do |c|
  c.build_settings.merge!(common)
  c.build_settings.merge!(
    'PRODUCT_BUNDLE_IDENTIFIER' => 'dev.kmpskills.sample.ios',
    'INFOPLIST_KEY_UILaunchScreen_Generation' => 'YES',
    'INFOPLIST_KEY_UIApplicationSceneManifest_Generation' => 'YES',
    'OTHER_LDFLAGS' => ['$(inherited)', '-framework', 'Shared', '-lsqlite3'],
    'ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS' => 'NO',
  )
end
tests.build_configurations.each do |c|
  c.build_settings.merge!(common)
  c.build_settings.merge!(
    'PRODUCT_BUNDLE_IDENTIFIER' => 'dev.kmpskills.sample.iosTests',
    'TEST_HOST' => '$(BUILT_PRODUCTS_DIR)/iosApp.app/iosApp',
    'BUNDLE_LOADER' => '$(TEST_HOST)',
  )
end
tests.add_dependency(app)

# Build the shared Kotlin framework before compiling Swift.
phase = app.new_shell_script_build_phase('Build shared framework')
phase.shell_script = <<~SH
  cd "$SRCROOT/.."
  ./gradlew :shared:embedAndSignAppleFrameworkForXcode
SH
phase.always_out_of_date = '1'
app.build_phases.delete(phase)
app.build_phases.insert(0, phase)

# ViewInspector via SwiftPM (test target only).
pkg = proj.new(Xcodeproj::Project::Object::XCRemoteSwiftPackageReference)
pkg.repositoryURL = 'https://github.com/nalexn/ViewInspector'
pkg.requirement = { 'kind' => 'exactVersion', 'version' => '0.10.5' }
proj.root_object.package_references << pkg
dep = proj.new(Xcodeproj::Project::Object::XCSwiftPackageProductDependency)
dep.product_name = 'ViewInspector'
dep.package = pkg
tests.package_product_dependencies << dep
bf = proj.new(Xcodeproj::Project::Object::PBXBuildFile)
bf.product_ref = dep
tests.frameworks_build_phase.files << bf

proj.save

scheme = Xcodeproj::XCScheme.new
scheme.add_build_target(app)
scheme.add_test_target(tests)
scheme.set_launch_target(app)
scheme.save_as(path, 'iosApp', true)
