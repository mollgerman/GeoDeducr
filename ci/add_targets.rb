require 'xcodeproj'
p = Xcodeproj::Project.open('GeoDeducr.xcodeproj')
app = p.targets.find { |t| t.name == 'GeoDeducr' }
def mk(p, app, type, name, file)
  t = p.new_target(type, name, :ios, '27.0')
  t.add_dependency(app)
  t.add_file_references(Dir.glob(file).sort.map { |f| p.new_file(f) })
  t.build_configurations.each do |c|
    c.build_settings.merge!('PRODUCT_NAME' => name, 'GENERATE_INFOPLIST_FILE' => 'YES', 'SWIFT_VERSION' => '6.0', 'CODE_SIGNING_ALLOWED' => 'NO',
      'PRODUCT_BUNDLE_IDENTIFIER' => "ci.#{name}", 'TARGETED_DEVICE_FAMILY' => '1', 'SDKROOT' => 'iphoneos')
    if type == :unit_test_bundle
      c.build_settings['TEST_HOST'] = '$(BUILT_PRODUCTS_DIR)/GeoDeducr.app/GeoDeducr'
      c.build_settings['BUNDLE_LOADER'] = '$(TEST_HOST)'
    else
      c.build_settings['TEST_TARGET_NAME'] = 'GeoDeducr'
    end
  end
  t
end
# The project has its own GeoDeducrTests target (a synchronized folder: every file in GeoDeducrTests/
# is in it, also CIExtras.swift here). Only its signing is changed for the runner.
ut = p.targets.find { |t| t.name == 'GeoDeducrTests' }
ut.build_configurations.each { |c| c.build_settings.merge!('CODE_SIGNING_ALLOWED' => 'NO', 'PRODUCT_BUNDLE_IDENTIFIER' => 'ci.GeoDeducrTests') }
ui = mk(p, app, :ui_test_bundle, 'GeoDeducrUITests', 'GeoDeducrUITests/Walkthrough.swift')
app.build_configurations.each { |c| c.build_settings['PRODUCT_BUNDLE_IDENTIFIER'] = 'ci.GeoDeducr'; c.build_settings['ENABLE_TESTABILITY'] = 'YES' }
p.save
s = Xcodeproj::XCScheme.new
s.add_build_target(app); s.set_launch_target(app); s.add_test_target(ut); s.add_test_target(ui)
s.save_as(p.path, 'CI')
