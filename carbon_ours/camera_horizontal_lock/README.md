# Native Super Steady Horizontal Lock 360° (`camera_horizontal_lock`)

Embeds **Super Steady Horizontal Lock 360°** directly into UN1CA Carbon IX (`dm1q` / `SM-S911B` / `SM-S9110`) with **zero LSPosed, Vector, or Zygisk dependency**.

## How It Works
1. **Camera feature flag:** Selectively merges `<local name="SUPPORT_SUPER_STEADY_HORIZONTAL_LOCK" value="true"/>` into `/system/system/cameradata/camera-feature.xml`.
2. **Native GPU library:** Installs `libufuk360.so` (`AHardwareBuffer` / `EGLImage` zero-copy frame rotation) at `/system/lib64/libufuk360.so` (`0644`, `u:object_r:system_lib_file:s0`).
3. **Zero-Xposed `framework.jar` shim (`Ltr/ufuk/lock/CarbonBridge;`):** Replaces all Xposed APIs with direct calls wired into:
   - `android.hardware.camera2.impl.CameraDeviceImpl.configureStreamsChecked(...)`
   - `android.hardware.camera2.impl.CameraDeviceImpl.close()`
   - `android.hardware.camera2.CaptureRequest$Builder.set(...)`
   - `android.view.SurfaceView.onAttachedToWindow()`

The bridge runs **only** inside `com.sec.android.app.camera` (cached per process) and can be toggled at runtime via `persist.sys.unica.horizon_lock` (default `true`).

## Credits
- **Horizontal Lock 360° engine & EGL renderer:** **Ufuk Kilidi**
- **Native `framework.jar` integration & `dm1q` enablement:** **ALRI Development**
