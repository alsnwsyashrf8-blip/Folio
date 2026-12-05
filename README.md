# Folio

كراس لكل شخص تعرفه.

## استخراج ملف APK عبر GitHub (من الهاتف أو الحاسوب)

1. أنشئ مستودعا جديدا في GitHub.
2. ارفع محتويات هذا المجلد كلها، بما فيها المجلد المخفي `.github`.
3. افتح تبويب Actions، واختر Build APK. يبدأ تلقائيا عند الرفع.
4. عند انتهائه بنجاح، نزل `Folio-apk` من أسفل صفحة التشغيل.

إن فشل البناء، انسخ رسالة الخطأ وأرسلها.

## البناء على حاسوبك

1. نزل خط Readex Pro من Google Fonts وضعه باسم `assets/fonts/ReadexPro.ttf`.
2. نفذ:

```
flutter create --platforms=android --org com.alsanusi --project-name folio .
flutter pub get
flutter build apk --release
```

3. احذف مجلد `test` الذي ينشئه الأمر الأول، وانسخ محتويات `android_res` إلى `android/app/src/main/res` ليظهر الشعار.

## تنبيه

ملف APK الناتج من GitHub موقع بمفتاح تجريبي يتغير كل مرة. لتثبيت نسخة أحدث فوق القديمة دون فقد البيانات يلزم مفتاح توقيع ثابت.
