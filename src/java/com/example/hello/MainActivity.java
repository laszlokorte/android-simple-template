package com.example.hello;

import android.app.Activity;
import android.os.Bundle;
import android.widget.TextView;

public class MainActivity extends Activity {

    static {
        System.loadLibrary("native");
    }

    public native int add(int a, int b);

    @Override
    protected void onCreate(Bundle b) {
        super.onCreate(b);

        setContentView(R.layout.activity_main);

        TextView helloText = findViewById(R.id.hello_text);

        helloText.setText(
            new StringBuilder("Calculated! 23 + 24 = ")
                .append(add(23, 42))
                .toString()
        );
    }
}
