# google_mlkit_text_recognition 以 compileOnly 引用可选脚本。
# 本应用仅使用 chinese / latin，release R8 时忽略未打包的日/韩/梵文类。
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**
