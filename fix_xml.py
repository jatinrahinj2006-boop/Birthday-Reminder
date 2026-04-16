import os

bg = '''<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <solid android:color="#1A1A1A"/>
    <corners android:radius="20dp"/>
    <stroke android:width="1dp" android:color="#2A2A2A"/>
</shape>'''

widget = '''<?xml version="1.0" encoding="utf-8"?>
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:orientation="vertical"
    android:background="@drawable/widget_background"
    android:padding="16dp"
    android:gravity="center">
    <TextView
        android:id="@+id/widget_emoji"
        android:layout_width="wrap_content"
        android:layout_height="wrap_content"
        android:text="&#127874;"
        android:textSize="32sp"
        android:layout_marginBottom="8dp"/>
    <TextView
        android:id="@+id/widget_name"
        android:layout_width="wrap_content"
        android:layout_height="wrap_content"
        android:text="Loading..."
        android:textColor="#FFFFFF"
        android:textSize="18sp"
        android:textStyle="bold"
        android:maxLines="1"
        android:ellipsize="end"/>
    <TextView
        android:id="@+id/widget_date"
        android:layout_width="wrap_content"
        android:layout_height="wrap_content"
        android:text=""
        android:textColor="#888888"
        android:textSize="13sp"
        android:layout_marginTop="4dp"/>
    <TextView
        android:id="@+id/widget_days"
        android:layout_width="wrap_content"
        android:layout_height="wrap_content"
        android:text=""
        android:textColor="#FFB347"
        android:textSize="15sp"
        android:textStyle="bold"
        android:layout_marginTop="8dp"/>
</LinearLayout>'''

os.makedirs('android/app/src/main/res/drawable', exist_ok=True)
os.makedirs('android/app/src/main/res/layout', exist_ok=True)

with open('android/app/src/main/res/drawable/widget_background.xml', 'w', encoding='utf-8', newline='') as f:
    f.write(bg)

with open('android/app/src/main/res/layout/birthday_widget.xml', 'w', encoding='utf-8', newline='') as f:
    f.write(widget)

print("Done! Both files written successfully.")
