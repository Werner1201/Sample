// Included in the staged Blood 0.0.26 NativeActivity host on the UI thread only.
// Android owns input composition. Return the UTF-8 draft when the dialog closes.
static void sample_editor_clear(BloodAndroidHost *host, JNIEnv *e) {
    if (host->sample_dialog) {
        jmethodID dismiss = blood_android_jni_method(e, host->sample_dialog, "dismiss", "()V");
        if (dismiss) (*e)->CallVoidMethod(e, host->sample_dialog, dismiss);
        blood_android_jni_clear_exception(e);
        (*e)->DeleteGlobalRef(e, host->sample_dialog);
        host->sample_dialog = NULL;
    }
    if (host->sample_field) {
        (*e)->DeleteGlobalRef(e, host->sample_field);
        host->sample_field = NULL;
    }
}

// JNI NewStringUTF only accepts modified UTF-8. Use the platform UTF-8 decoder
// so supplementary characters in labels and drafts survive a round trip.
static jstring sample_string(JNIEnv *e, const uint8_t *data, size_t length) {
    if (length > 4096) return NULL;
    jclass type = (*e)->FindClass(e, "java/lang/String");
    if (!type) return NULL;
    jmethodID init = (*e)->GetMethodID(e, type, "<init>", "([BLjava/lang/String;)V");
    if (!init) return NULL;
    jstring charset = (*e)->NewStringUTF(e, "UTF-8");
    if (!charset) return NULL;
    jbyteArray bytes = (*e)->NewByteArray(e, (jsize)length);
    if (!bytes) return NULL;
    if (length) (*e)->SetByteArrayRegion(e, bytes, 0, (jsize)length, (const jbyte *)data);
    if ((*e)->ExceptionCheck(e)) return NULL;
    return (jstring)(*e)->NewObject(e, type, init, bytes, charset);
}

#define SAMPLE_REQUIRE(x) do { if (!(x) || (*e)->ExceptionCheck(e)) goto done; } while (0)
#define SAMPLE_METHOD(obj, name, sig) blood_android_jni_method(e, obj, name, sig)

int32_t sample_input_open(uint64_t handle, const uint8_t *title, size_t tn,
                          const uint8_t *value, size_t vn, int32_t numeric, int32_t limit) {
    BloodAndroidHost *host = blood_android_borrow_lookup_pinned(handle);
    if (!host) return 0;
    JNIEnv *e = host->activity->env;
    int32_t result = 0;
    if (!e || host->sample_dialog || limit < 1 || limit > 512) goto release;
    if ((*e)->PushLocalFrame(e, 40) != JNI_OK) { blood_android_jni_clear_exception(e); goto release; }
    jobject activity = host->activity->clazz;
    jstring caption = sample_string(e, title, tn);
    SAMPLE_REQUIRE(caption);
    jstring initial = sample_string(e, value, vn);
    SAMPLE_REQUIRE(initial);
    jclass edit = (*e)->FindClass(e, "android/widget/EditText");
    SAMPLE_REQUIRE(edit);
    jmethodID ctor = (*e)->GetMethodID(e, edit, "<init>", "(Landroid/content/Context;)V");
    SAMPLE_REQUIRE(ctor);
    jobject field = (*e)->NewObject(e, edit, ctor, activity);
    SAMPLE_REQUIRE(field);
    jmethodID method = SAMPLE_METHOD(field, "setSingleLine", "(Z)V");
    SAMPLE_REQUIRE(method);
    (*e)->CallVoidMethod(e, field, method, JNI_TRUE);
    SAMPLE_REQUIRE(true);
    method = SAMPLE_METHOD(field, "setInputType", "(I)V");
    SAMPLE_REQUIRE(method);
    (*e)->CallVoidMethod(e, field, method, numeric ? 0x2002 : 0x4001);
    SAMPLE_REQUIRE(true);
    jclass filter = (*e)->FindClass(e, "android/text/InputFilter$LengthFilter");
    SAMPLE_REQUIRE(filter);
    ctor = (*e)->GetMethodID(e, filter, "<init>", "(I)V");
    SAMPLE_REQUIRE(ctor);
    jobject length = (*e)->NewObject(e, filter, ctor, limit);
    SAMPLE_REQUIRE(length);
    jclass base = (*e)->FindClass(e, "android/text/InputFilter");
    SAMPLE_REQUIRE(base);
    jobjectArray filters = (*e)->NewObjectArray(e, 1, base, length);
    SAMPLE_REQUIRE(filters);
    method = SAMPLE_METHOD(field, "setFilters", "([Landroid/text/InputFilter;)V");
    SAMPLE_REQUIRE(method);
    (*e)->CallVoidMethod(e, field, method, filters);
    SAMPLE_REQUIRE(true);
    method = SAMPLE_METHOD(field, "setText", "(Ljava/lang/CharSequence;)V");
    SAMPLE_REQUIRE(method);
    (*e)->CallVoidMethod(e, field, method, initial);
    SAMPLE_REQUIRE(true);
    method = SAMPLE_METHOD(field, "setSelectAllOnFocus", "(Z)V");
    SAMPLE_REQUIRE(method);
    (*e)->CallVoidMethod(e, field, method, JNI_TRUE);
    SAMPLE_REQUIRE(true);

    jclass builder_type = (*e)->FindClass(e, "android/app/AlertDialog$Builder");
    SAMPLE_REQUIRE(builder_type);
    ctor = (*e)->GetMethodID(e, builder_type, "<init>", "(Landroid/content/Context;)V");
    SAMPLE_REQUIRE(ctor);
    jobject builder = (*e)->NewObject(e, builder_type, ctor, activity);
    SAMPLE_REQUIRE(builder);
    method = SAMPLE_METHOD(builder, "setTitle", "(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;");
    SAMPLE_REQUIRE(method);
    SAMPLE_REQUIRE((*e)->CallObjectMethod(e, builder, method, caption));
    method = SAMPLE_METHOD(builder, "setView", "(Landroid/view/View;)Landroid/app/AlertDialog$Builder;");
    SAMPLE_REQUIRE(method);
    SAMPLE_REQUIRE((*e)->CallObjectMethod(e, builder, method, field));
    method = SAMPLE_METHOD(builder, "setPositiveButton", "(ILandroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;");
    SAMPLE_REQUIRE(method);
    SAMPLE_REQUIRE((*e)->CallObjectMethod(e, builder, method, 17039370, NULL)); // android.R.string.ok
    method = SAMPLE_METHOD(builder, "create", "()Landroid/app/AlertDialog;");
    SAMPLE_REQUIRE(method);
    jobject dialog = (*e)->CallObjectMethod(e, builder, method);
    SAMPLE_REQUIRE(dialog);
    method = SAMPLE_METHOD(dialog, "getWindow", "()Landroid/view/Window;");
    SAMPLE_REQUIRE(method);
    jobject window = (*e)->CallObjectMethod(e, dialog, method);
    SAMPLE_REQUIRE(window);
    method = SAMPLE_METHOD(window, "setSoftInputMode", "(I)V");
    SAMPLE_REQUIRE(method);
    (*e)->CallVoidMethod(e, window, method, 0x15); // ALWAYS_VISIBLE | ADJUST_RESIZE
    SAMPLE_REQUIRE(true);
    method = SAMPLE_METHOD(field, "requestFocus", "()Z");
    SAMPLE_REQUIRE(method);
    (*e)->CallBooleanMethod(e, field, method);
    SAMPLE_REQUIRE(true);
    host->sample_field = (*e)->NewGlobalRef(e, field);
    SAMPLE_REQUIRE(host->sample_field);
    host->sample_dialog = (*e)->NewGlobalRef(e, dialog);
    SAMPLE_REQUIRE(host->sample_dialog);
    method = SAMPLE_METHOD(dialog, "show", "()V");
    SAMPLE_REQUIRE(method);
    (*e)->CallVoidMethod(e, dialog, method);
    SAMPLE_REQUIRE(true);
    result = 1;
done:
    blood_android_jni_clear_exception(e);
    if (!result) sample_editor_clear(host, e);
    (*e)->PopLocalFrame(e, NULL);
release:
    (void)blood_android_unpin(host);
    return result;
}

// -2 means the dialog is still open, -1 means the draft could not be read.
int32_t sample_input_read(uint64_t handle, uint8_t *out, size_t cap) {
    BloodAndroidHost *host = blood_android_borrow_lookup_pinned(handle);
    if (!host) return -1;
    JNIEnv *e = host->activity->env;
    int32_t result = -1;
    if (!e || !host->sample_dialog) goto release;
    if ((*e)->PushLocalFrame(e, 16) != JNI_OK) { blood_android_jni_clear_exception(e); goto release; }
    jmethodID method = SAMPLE_METHOD(host->sample_dialog, "isShowing", "()Z");
    SAMPLE_REQUIRE(method);
    jboolean showing = (*e)->CallBooleanMethod(e, host->sample_dialog, method);
    SAMPLE_REQUIRE(true);
    if (showing) { result = -2; goto done; }
    method = SAMPLE_METHOD(host->sample_field, "getText", "()Landroid/text/Editable;");
    SAMPLE_REQUIRE(method);
    jobject text = (*e)->CallObjectMethod(e, host->sample_field, method);
    SAMPLE_REQUIRE(text);
    method = SAMPLE_METHOD(text, "toString", "()Ljava/lang/String;");
    SAMPLE_REQUIRE(method);
    jobject value = (*e)->CallObjectMethod(e, text, method);
    SAMPLE_REQUIRE(value);
    jstring charset = (*e)->NewStringUTF(e, "UTF-8");
    SAMPLE_REQUIRE(charset);
    method = SAMPLE_METHOD(value, "getBytes", "(Ljava/lang/String;)[B");
    SAMPLE_REQUIRE(method);
    jbyteArray bytes = (*e)->CallObjectMethod(e, value, method, charset);
    SAMPLE_REQUIRE(bytes);
    jsize n = (*e)->GetArrayLength(e, bytes);
    SAMPLE_REQUIRE(n >= 0 && (size_t)n <= cap);
    if (n) (*e)->GetByteArrayRegion(e, bytes, 0, n, (jbyte *)out);
    SAMPLE_REQUIRE(true);
    result = n;
done:
    blood_android_jni_clear_exception(e);
    if (result != -2) sample_editor_clear(host, e);
    (*e)->PopLocalFrame(e, NULL);
release:
    (void)blood_android_unpin(host);
    return result;
}
#undef SAMPLE_REQUIRE
#undef SAMPLE_METHOD
