# Flutter plugin AARs (google_mobile_ads, image_cropper, flutter_secure_storage,
# permission_handler, image_picker, hive_flutter, go_router, riverpod, dio) each
# ship their own consumer-rules.pro, which the Android Gradle Plugin merges in
# automatically when minifyEnabled is on — no manual keep rules needed for them.
