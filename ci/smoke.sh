#!/usr/bin/env bash
# Installs the APK on an emulator, walks through the app and takes screenshots.
set -x
mkdir -p shots
adb install -r app-release.apk || exit 1
shot() { sleep 4; adb exec-out screencap -p > "shots/$1.png"; }
# Taps the node whose content description or text contains $1.
tap() {
  adb shell uiautomator dump /sdcard/ui.xml >/dev/null
  adb pull /sdcard/ui.xml ui.xml >/dev/null
  xy=$(python3 - "$1" <<'PY'
import re,sys,xml.etree.ElementTree as E
for n in E.parse('ui.xml').iter('node'):
    if sys.argv[1] in n.get('content-desc','')+'|'+n.get('text','')+'|'+n.get('hint',''):
        x1,y1,x2,y2=map(int,re.findall(r'\d+',n.get('bounds')))
        print((x1+x2)//2,(y1+y2)//2); break
PY
)
  if [ -n "$xy" ]; then adb shell input tap $xy; else echo "NOT FOUND: $1"; fi
  sleep 2
}
adb shell settings put global hide_error_dialogs 1
adb shell am broadcast -a android.intent.action.CLOSE_SYSTEM_DIALOGS
sleep 20
adb logcat -c
adb shell am start -W -n com.alsanusi.folio/.MainActivity
sleep 12; shot 01-home
tap "Add person"; shot 02-form
adb shell input text Sam; tap "Save"; shot 03-person
tap "Notebook"; shot 04-notebook
tap "Edit"; adb shell input text "Hello%sFolio"; shot 05-editor
tap "Save"; tap "New page"; shot 06-page-two
tap "Previous"; shot 06b-page-one-saved
adb shell input keyevent BACK; sleep 2; adb shell input keyevent BACK; shot 07-home-list
tap "Settings"; shot 08-settings
tap "About Folio"; shot 09-about
adb shell input keyevent BACK; sleep 2
tap "Dark"; shot 10-settings-dark
tap "العربية"; shot 11-settings-arabic
adb shell input keyevent BACK; shot 12-home-arabic-dark
tap "Sam"; tap "الكراس"; shot 13-notebook-arabic
adb logcat -d | grep -E "flutter|AndroidRuntime|FATAL|Impeller" > shots/log.txt
exit 0
