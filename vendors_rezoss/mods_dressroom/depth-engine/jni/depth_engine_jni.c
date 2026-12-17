/* Copyright (c) 2026 Rezoss
 * SPDX-License-Identifier: GPL-3.0-or-later
 * JNI bridge: runs the Depth Anything V2 Small DLC through the bundled QAIRT SNPE
 * (dlopen from the app's native lib dir, never the vendor 2.10 runtime).
 * DSP (HTP V73, unsigned PD) first, CPU fallback. Float ITensor I/O.
 */
#include <dlfcn.h>
#include <jni.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <android/log.h>

#define TAG "DressroomDepthJNI"
#define LOGI(...) __android_log_print(ANDROID_LOG_INFO, TAG, __VA_ARGS__)
#define LOGE(...) __android_log_print(ANDROID_LOG_ERROR, TAG, __VA_ARGS__)

typedef void *H;
typedef struct {
    void *lib;
    H container, snpe, inMap, outMap, inTensor;
    char inName[128], outName[128];
    size_t inCount;
    H (*GetVersion)(void);
    const char *(*VersionStr)(H);
    const char *(*LastError)(void);
    H (*Open)(const char *);
    void (*ContainerDelete)(H);
    H (*RtCreate)(void);
    int (*RtAdd)(H, int);
    void (*RtDelete)(H);
    H (*BuilderCreate)(H);
    int (*BuilderOrder)(H, H);
    int (*BuilderPerf)(H, int);
    int (*BuilderPlatform)(H, H);
    H (*BuilderBuild)(H);
    void (*BuilderDelete)(H);
    H (*PcCreate)(void);
    int (*PcSetOptions)(H, const char *);
    void (*PcDelete)(H);
    void (*SnpeDelete)(H);
    H (*InNames)(H);
    H (*InDims)(H, const char *);
    size_t (*SlSize)(H);
    const char *(*SlAt)(H, size_t);
    void (*SlDelete)(H);
    size_t (*ShRank)(H);
    size_t (*ShAt)(H, size_t);
    void (*ShDelete)(H);
    H (*CreateTensor)(H);
    void (*TensorDelete)(H);
    void *(*TensorData)(H);
    size_t (*TensorSize)(H);
    H (*MapCreate)(void);
    void (*MapAdd)(H, const char *, H);
    H (*MapNames)(H);
    H (*MapGet)(H, const char *);
    void (*MapDelete)(H);
    int (*Execute)(H, H, H);
} Engine;

static char g_info[1024];

static double now_ms(void) {
    struct timespec t; clock_gettime(CLOCK_MONOTONIC, &t);
    return t.tv_sec * 1e3 + t.tv_nsec / 1e6;
}

static int bind(Engine *e) {
#define B(field, sym) if (!(*(void **)&e->field = dlsym(e->lib, sym))) { snprintf(g_info, sizeof g_info, "missing symbol %s", sym); return 0; }
    B(GetVersion, "Snpe_Util_GetLibraryVersion") B(VersionStr, "Snpe_DlVersion_ToString")
    B(LastError, "Snpe_ErrorCode_GetLastErrorString") B(Open, "Snpe_DlContainer_Open")
    B(ContainerDelete, "Snpe_DlContainer_Delete") B(RtCreate, "Snpe_RuntimeList_Create")
    B(RtAdd, "Snpe_RuntimeList_Add") B(RtDelete, "Snpe_RuntimeList_Delete")
    B(BuilderCreate, "Snpe_SNPEBuilder_Create") B(BuilderOrder, "Snpe_SNPEBuilder_SetRuntimeProcessorOrder")
    B(BuilderPerf, "Snpe_SNPEBuilder_SetPerformanceProfile") B(BuilderPlatform, "Snpe_SNPEBuilder_SetPlatformConfig")
    B(BuilderBuild, "Snpe_SNPEBuilder_Build") B(BuilderDelete, "Snpe_SNPEBuilder_Delete")
    B(PcCreate, "Snpe_PlatformConfig_Create") B(PcSetOptions, "Snpe_PlatformConfig_SetPlatformOptions")
    B(PcDelete, "Snpe_PlatformConfig_Delete") B(SnpeDelete, "Snpe_SNPE_Delete")
    B(InNames, "Snpe_SNPE_GetInputTensorNames") B(InDims, "Snpe_SNPE_GetInputDimensions")
    B(SlSize, "Snpe_StringList_Size") B(SlAt, "Snpe_StringList_At") B(SlDelete, "Snpe_StringList_Delete")
    B(ShRank, "Snpe_TensorShape_Rank") B(ShAt, "Snpe_TensorShape_At") B(ShDelete, "Snpe_TensorShape_Delete")
    B(CreateTensor, "Snpe_Util_CreateITensor") B(TensorDelete, "Snpe_ITensor_Delete")
    B(TensorData, "Snpe_ITensor_GetData") B(TensorSize, "Snpe_ITensor_GetSize")
    B(MapCreate, "Snpe_TensorMap_Create") B(MapAdd, "Snpe_TensorMap_Add")
    B(MapNames, "Snpe_TensorMap_GetTensorNames") B(MapGet, "Snpe_TensorMap_GetTensor_Ref")
    B(MapDelete, "Snpe_TensorMap_Delete") B(Execute, "Snpe_SNPE_ExecuteITensors")
#undef B
    return 1;
}

static void destroy(Engine *e) {
    if (!e) return;
    if (e->snpe) e->SnpeDelete(e->snpe);
    if (e->inMap) e->MapDelete(e->inMap);
    if (e->outMap) e->MapDelete(e->outMap);
    if (e->inTensor) e->TensorDelete(e->inTensor);
    if (e->container) e->ContainerDelete(e->container);
    /* libSNPE stays loaded: unloading FastRPC-backed libraries is not safe. */
    free(e);
}

static H build(Engine *e, int runtime) {
    H rl = e->RtCreate(); e->RtAdd(rl, runtime);
    H b = e->BuilderCreate(e->container);
    e->BuilderOrder(b, rl);
    e->BuilderPerf(b, 5 /* BURST */);
    H pc = NULL;
    if (runtime == 2) { pc = e->PcCreate(); e->PcSetOptions(pc, "unsignedPD:ON"); e->BuilderPlatform(b, pc); }
    H s = e->BuilderBuild(b);
    e->BuilderDelete(b); e->RtDelete(rl);
    if (pc) e->PcDelete(pc);
    return s;
}

JNIEXPORT jlong JNICALL
Java_io_mesalabs_dressroom_depth_DepthEngine_nativeCreate(JNIEnv *env, jclass cls, jstring jLibDir, jstring jDlc, jboolean allowDsp) {
    (void)cls;
    const char *libDir = (*env)->GetStringUTFChars(env, jLibDir, NULL);
    const char *dlcPath = (*env)->GetStringUTFChars(env, jDlc, NULL);
    Engine *e = calloc(1, sizeof *e);
    char path[1024], adsp[1024];
    jlong result = 0;
    g_info[0] = 0;
    /* The FastRPC loader looks up libSnpeHtpV73Skel.so via ADSP_LIBRARY_PATH. */
    snprintf(adsp, sizeof adsp, "%s;/vendor/lib/rfsa/adsp;/vendor/dsp/cdsp;/vendor/dsp", libDir);
    setenv("ADSP_LIBRARY_PATH", adsp, 1);
    snprintf(path, sizeof path, "%s/libSNPE.so", libDir);
    e->lib = dlopen(path, RTLD_NOW | RTLD_LOCAL);
    if (!e->lib) { snprintf(g_info, sizeof g_info, "dlopen: %s", dlerror()); goto out; }
    if (!bind(e)) goto out;
    /* File-backed open: SNPE 2.5x defers record loading and keeps reading the source. */
    e->container = e->Open(dlcPath);
    if (!e->container) { snprintf(g_info, sizeof g_info, "container: %s", e->LastError()); goto out; }
    double t0 = now_ms();
    const char *rtName = "dsp";
    char dspErr[400] = "";
    if (allowDsp) e->snpe = build(e, 2);
    if (!e->snpe) {
        if (allowDsp) snprintf(dspErr, sizeof dspErr, " (dsp failed: %s)", e->LastError());
        rtName = "cpu";
        e->snpe = build(e, 0);
    }
    if (!e->snpe) { snprintf(g_info, sizeof g_info, "build failed: %s%s", e->LastError(), dspErr); goto out; }
    double buildMs = now_ms() - t0;
    H names = e->InNames(e->snpe);
    snprintf(e->inName, sizeof e->inName, "%s", e->SlAt(names, 0));
    e->SlDelete(names);
    H shape = e->InDims(e->snpe, e->inName);
    e->inTensor = e->CreateTensor(shape);
    e->ShDelete(shape);
    e->inCount = e->TensorSize(e->inTensor);
    e->inMap = e->MapCreate();
    e->MapAdd(e->inMap, e->inName, e->inTensor);
    e->outMap = e->MapCreate();
    snprintf(g_info, sizeof g_info, "SNPE %s runtime=%s build=%.0fms input=%s[%zu]%s",
             e->VersionStr(e->GetVersion()), rtName, buildMs, e->inName, e->inCount, dspErr);
    LOGI("%s", g_info);
    result = (jlong)(intptr_t)e;
out:
    if (!result) { LOGE("create failed: %s", g_info); destroy(e); }
    (*env)->ReleaseStringUTFChars(env, jLibDir, libDir);
    (*env)->ReleaseStringUTFChars(env, jDlc, dlcPath);
    return result;
}

JNIEXPORT jstring JNICALL
Java_io_mesalabs_dressroom_depth_DepthEngine_nativeInfo(JNIEnv *env, jclass cls) {
    (void)cls;
    return (*env)->NewStringUTF(env, g_info);
}

/* in: NHWC float RGB 0..1, out: model output (H*W floats). Returns 0 on success. */
JNIEXPORT jint JNICALL
Java_io_mesalabs_dressroom_depth_DepthEngine_nativeRun(JNIEnv *env, jclass cls, jlong handle, jfloatArray in, jfloatArray out) {
    (void)cls;
    Engine *e = (Engine *)(intptr_t)handle;
    if (!e) return -1;
    if ((size_t)(*env)->GetArrayLength(env, in) != e->inCount) return -2;
    (*env)->GetFloatArrayRegion(env, in, 0, (jsize)e->inCount, (jfloat *)e->TensorData(e->inTensor));
    double t0 = now_ms();
    int rc = e->Execute(e->snpe, e->inMap, e->outMap);
    if (rc) { snprintf(g_info, sizeof g_info, "execute rc=%d: %s", rc, e->LastError()); LOGE("%s", g_info); return -3; }
    H names = e->MapNames(e->outMap);
    H t = e->MapGet(e->outMap, e->SlAt(names, 0));
    e->SlDelete(names);
    size_t cnt = e->TensorSize(t);
    jsize outLen = (*env)->GetArrayLength(env, out);
    if ((size_t)outLen < cnt) return -4;
    (*env)->SetFloatArrayRegion(env, out, 0, (jsize)cnt, (const jfloat *)e->TensorData(t));
    LOGI("execute %.1f ms (%zu outputs)", now_ms() - t0, cnt);
    return 0;
}

JNIEXPORT void JNICALL
Java_io_mesalabs_dressroom_depth_DepthEngine_nativeRelease(JNIEnv *env, jclass cls, jlong handle) {
    (void)env; (void)cls;
    destroy((Engine *)(intptr_t)handle);
}
