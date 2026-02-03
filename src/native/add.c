#include <jni.h>

JNIEXPORT jint JNICALL Java_com_example_hello_MainActivity_add(JNIEnv *env,
                                                               jobject thiz,
                                                               jint a, jint b) {
  return a + b;
}
