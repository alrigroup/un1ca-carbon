# UN1CA Carbon IX (`v1.2` → `v1.3`) — Changelog & Checklist de Testes

> **Base atual:** `S911BXXSAGZL3` (`SM-S911B/OXM`, One UI 9.0 • Android 17 • SDK 37 • Binary A)  
> **Branch:** `dev-carbon-ix-v1.3`  
> **Escopo:** lista consolidada a partir do histórico git (`IX-v1.2` → `b1c50277`) + alterações locais em 2026-12-25.

---

## 1. Changelog (Rascunho para Release Notes `IX-v1.3`)

### Base & Estabilidade (inclui hotfix `v1.2.1`)
- **Firmware Base:** atualizado de `S911BXXUAGZIF` (`v1.2`/`v1.2.1`) para **`S911BXXSAGZL3`** *(passando por `GZK4` durante o dev)*.
- **WindowManagerService (`v1.2.1`):** proteção contra `NullPointerException` em Privacy Display (`ce221f4c`).
- **Camera / AudioTask (`v1.2.1`):** proteção para captura concorrente de áudio (`ce221f4c`).
- **Adaptive Colour Tone / EAD (NPL `6208867f`):** `0002-Resolve-framework-EAD-arrays-by-name.patch` em `EnvironmentAdaptiveDisplay.apk` (resolução dinâmica por nome via `getIdentifier` em vez de IDs numéricos fixos de One UI 8.5). *(Validar aplicação contra `pa2qxxx` no build `GZL3`.)*
- **Fix `security_patch=` grep (NPL `615facfd` / `7db354a5`):** corrigido em `build_direct_flashable_zip.sh`, `build_full_ota_zip.sh`, `build_incremental_ota_zip.sh` e `install_utils.sh` para não casar `security_patch_version`.
- **Partição Cache:** `TARGET_CACHE_PARTITION_SIZE=838860800` (800 MiB) calibrado no `target_dm1q/config.sh` para suportar OTA via TWRP.

### Kernel, Root & Play Integrity
- **Novo provedor de kernel opcional:** `s23-ksu-next` (**Linux 5.15.226**) em `carbon_ours/kernel_engine/ksu-next/` (selecionável via `CARBON_KERNEL_PROVIDER=s23-ksu-next`). *Padrão continua `gorhanhee 5.15.220`.*
- **TEE Simulator (`95100e3`):** portado em `core_unica/mods/tee-simulator/` *(desabilitado por padrão para não colidir com `keybox`)*.

### Galaxy Store & Galaxy AI Search
- **Galaxy Store:** `_BUMP_DECODED_APK_VERSION` (`999999999`) aplicado a `AODService_v80`, `SamsungSmartSuggestions`, `SamsungIntelliVoiceServices` e `SamsungAiCore` para evitar loops de atualização por divergência de assinatura.
- **SemanticSearchCore (`com.samsung.android.ssco`):** adicionado `privapp-permissions-com.samsung.android.ssco.xml` para que o serviço carregue corretamente no boot.

### Câmera, Vídeo & Galeria
- **HDR10+ & Wide Color Gamut (Issue `#17`):** restauradas as 3 flags em `floating_feature.xml` (`MMFW`, `LCD` e `CAMERA_SUPPORT_HDR10_PLUS`).
- **Log Video (`V1.0`):** `SEC_FLOATING_FEATURE_CAMERA_CONFIG_LOG_VIDEO=V1.0`, `SUPPORT_LOG_VIDEO=true` e `SEC_FLOATING_FEATURE_GALLERY_SUPPORT_LOG_CORRECT_COLOR=TRUE`.
- **Audio Eraser:** novo módulo `carbon_ours/camera_hdr_audio_eraser/` com merge seletivo e permissões `0 0`.
- **Smooth Lens Zoom (staged, desativado):** `0011-Add-opt-in-eased-lens-zoom-transition.patch.disabled` (Rezoss `687cfab5`, créditos AhmdHaris) em `SamsungCamera.apk/` — aguardando extração da `GZL3` para validar offsets smali antes de ativar (vem OFF por padrão nas configurações da câmera).

### Interface, Lockscreen & Settings
- **Boot Animation Samsung:** re-renderizada com fonte oficial **Samsung Sharp Sans** e ciclo de pulso suavizado (`24 fps`, `1.75s`).
- **Dressroom-Advanced:** portado em `vendors_rezoss/mods_dressroom/`.
- **Dynamic Island:** portado em `vendors_rezoss/mods_island/` + controller no Carbon Settings (`0007`).
- **Troubleshooting Menu + M3 Expressive UI Kit:** portados no Carbon Settings (`0014` + `0020`), com worker `/system/bin/unica-troubleshooting`, `.rc` e política SELinux.
- **Som no desligamento:** `bootsound/services.jar/0001-Honor-power-sound-toggle-on-shutdown.patch` respeita o toggle `persist.sys.unica.bootsound`.

### Energia & Debloat
- **Economia Máxima (SmartManagerCN):** switches opcionais de suspensão de apps essenciais (`SmartManagerCN.apk.00/.01` + `services.jar 0004`).
- **Debloat Meta:** remoção reforçada de `FBAppManager*`, `FBInstaller*` e `FBServices*` em `carbon_ours/telemetry_debloat/`.

### Áudio (Créditos: **@Ronan**)
- **ViPER4Android:** portado em `vendors_rezoss/mods_viper/` + controller no Carbon Settings (`0016`).
- **Speaker Profile 26% (`zz_speaker_profile26`, `zzz_legacy_compression`, `zzz_speaker_streams26`):** estrutura pronta em `carbon_ours/` *(aguardando calibração contra a `GZL3`)*.
- **Novo kit `carbon_ours/ronan_s25u_audio/` (S25U Audio + LHDC V5):** adicionado e linkado em `make_carbon.sh` *(mantido com `disable` por segurança até adaptar de `dm3q` para `dm1q` `GZL3` e reassinar o `com.android.bt.apex` LHDC com `OFFICIAL_CARBON_KEYS`)*.

### OTA Nativa & Build Engine
- **Cliente OTA (`carbon_ours/carbon_ota/`):** updater nativo, `.rc`, SELinux `ota.cil` e hooks TWRP *(requer gerar `trust.der` com `OFFICIAL_CARBON_KEYS` antes do release)*.
- **Carbon Engine C++20:** recompilado com novo subcomando **`ota-manifest`** (gera `dm1q.json` para `un1ca-carbon.alri.dev/ota/dm1q.json`, ZIP no Google Drive) e referências atualizadas para `S911BXXSAGZL3`.
- **Modelo hierárquico `/Carbonfile` (estilo Make/Kbuild):** 9 módulos nativos (`187` passos declarativos — conversão **181/181 verificada** do `Carbonfile.json`, mantido como fallback via `recipe --json`) + auto-detecção de 9 módulos `customize.sh` da UN1CA.
- **Novos subcomandos no `carbon-engine`:** `plan` (`--dump-recipe`), `doctor` e correção de `EvaluateCondition` (suporte a valores com ou sem aspas + `TARGET_CODENAME`).
- **Limpeza e organização do repositório:** `docs/` separado em `releases/`, `v1.3/`, `reports/` e `calibration/`; checksums `.sha256` movidos para `docs/releases/checksums/`; removidos `carbon_ours/bootanimation_carbon.zip` (40 MB duplicado) e `vendors_rezoss/mods_qwen/` (sem uso).

### Não portados (propositalmente)
- `0003-Add-Battery-Saving-controls` (sobrepõe ao `carbon_power_engine`).
- `scheduled-power-on` (travado em `dm3q` / `sec_pon_alarm.ko`).
- `native-now-nudge 0015/0016` (APIs ausentes no `SamsungSmartSuggestions.apk` local).

---

## 2. Checklist de Testes no `dm1q`

### Boot, Instalação & Sistema
- [ ] Clean flash da `UN1CA_Carbon_IX_1.3_dm1q_GZL3.zip` sem bootloop / Rescue Party.
- [ ] Dirty flash sobre `v1.2` / `v1.2.1` preservando dados.
- [ ] Boot animation Samsung com fonte Sharp Sans e pulso suave (`24 fps`).
- [ ] Toggle de som de boot/desligamento funcionando também no **shutdown**.
- [ ] Sem crash de `WindowManagerService` / Privacy Display.

### Galaxy Store & AI
- [ ] *Personal Data Intelligence* e *Samsung Intelligence Service* não ficam travados na fila da Galaxy Store.
- [ ] `pm list packages | grep ssco` retorna `com.samsung.android.ssco`.
- [ ] Busca no Finder e no Settings funcionando com recursos de IA.

### Câmera, HDR10+ & Galeria
- [x] `Wide Color Gamut: true` (DRM Info) e `hdrSdrRatio` dinâmico em playback HDR10/HDR10+ (Issue `#17`).
- [x] Gravação HDR10+ sem imagem lavada.
- [ ] Lentes `0.6x` / `1x` / `3x` / Selfie sem crash.
- [ ] Pro Video + **Log Video (`V1.0`)** + captura concorrente de áudio estável.
- [ ] Galeria: **Log Color Correct** e **Audio Eraser** sem crash nem denial SELinux.

### UI, Energia & Debloat
- [ ] Dressroom-Advanced e Dynamic Island / Now Bar sem crash no `SystemUI`/`AODService`.
- [ ] Menu **Troubleshooting** abre dentro do Carbon Settings sem erros.
- [ ] Switches opcionais de apps essenciais na **Economia Máxima** (Device Care).
- [ ] `com.facebook.appmanager` / `com.facebook.system` / `com.facebook.services` ausentes.

### Áudio
- [ ] ViPER4Android abre e aplica efeitos pelo menu no Carbon Settings.
- [ ] Módulos do **@Ronan** calibrados para `GZL3` — speaker em 90%–100% sem distorção, chamadas e Bluetooth.
- [ ] *(Se ativar LHDC V5)* codec `LHDCV5` negociando, reprodução/pause/reconexão e `com.android.bt.apex` assinado com `OFFICIAL_CARBON_KEYS`.

### Kernel, Play Integrity & OTA
- [ ] Wi-Fi, 5G/LTE, térmica e deep sleep estáveis (no kernel escolhido).
- [ ] Play Integrity: `MEETS_BASIC_INTEGRITY`, `MEETS_DEVICE_INTEGRITY` e `MEETS_STRONG_INTEGRITY`.
- [ ] OTA: `trust.der` gerado, manifesto `dm1q.json` gerado com `carbon-engine ota-manifest` e exibição manual (zero update silencioso).

---

## 3. Registro da 1ª Build de Teste (`GZL3` — 2026-12-25)

- **Arquivo:** `/mnt/apps/ALRIGROUP/Releases/UN1CA_Carbon_IX_1.3+_dm1q_GZL3.zip` (symlink em `out/UN1CA_Carbon_IX_1.3+_dm1q_GZL3.zip`)
- **Tamanho:** `8.6G`
- **SHA-256:** `3bb7963d0f15785c317af66b1d520df66ec651e2efb3aaecd25304a3169373dd`
- **Modo:** Teste (`DEBUG=true`, `ROM_IS_OFFICIAL=false` — ZIP não assinado por `signapk`, movido de `rom.zip`)
- **Kernel:** `gorhanhee` (`5.15.220`)
- **OTA `trust.der`:** gerado em `carbon_ours/carbon_ota/ota/trust.der` (`550 bytes`, `OFFICIAL_CARBON_KEYS`)

### Correções e workarounds aplicados nesta build
- **Ferramentas de build instaladas/ajustadas:** `aapt2` e `zipalign` (SDK 36.0.0) em `~/.local/bin/`, `apktool` **v3.0.3** (suporte a `dexVersion` do Android 17), `signapk.jar` (fat jar de `external/signapk`) em `out/tools/bin/`, `mkfs.erofs` **v1.8.4-250126** em `out/tools/bin/` (suporte a `--fs-config-file` e `--block-list-file`, ausente no 1.9.4 do Arch), `img2sdat` em `out/tools/bin/` e symlink `prebuilts/bootable` → `core_unica/prebuilts/bootable`.
- **Extração `GZL3`:** feita via `scripts/extract_fw.sh --force` para `out/fw/SM-S911B_OXM` (preservando `fs_config-*`, `file_context-*`, `kernel/` e `avb/vbmeta_patched.img`).
- **`carbon_ours/ronan_s25u_audio/`:** adaptado para aceitar `dm1q|dm3q` e copiar `payload/` diretamente via `ADD_TO_WORK_DIR` (ainda pulando `lhdc/payload/system/system/apex/com.android.bt.apex` por usar AOSP test-keys). Módulos concorrentes `zz_speaker_profile26`, `zzz_legacy_compression` e `zzz_speaker_streams26` mantidos com `disable`.
- **Módulos temporariamente desativados para esta 1ª build:** `vendors_rezoss/mods_dressroom/disable` (ABI do `AODService_v80.apk` mudou na `GZL3`: `Laod/rl2;->w(I)Z`) e `vendors_rezoss/mods_viper/disable` (`ViPER4Android-RE-v2.1.1.zip` ausente).
- **Espaço em disco:** ZIP truncado anterior (`6.9G`) removido; build final movida para `/mnt/apps/ALRIGROUP/Releases/` (`1.6T` livres), mantendo `24G` livres no `/`.
- **Adaptive `ResourceProfile` no `carbon-engine`:** adicionado (`7 jobs`, `-Xmx2560m` em `28` threads / `31 GiB` RAM) para evitar OOM em builds paralelos.

### Correção de bootloop no `init` / SELinux (`prophide` vs `carbon_ota`)
- **Sintoma:** após o 1º sideload, o aparelho reiniciava de volta para o TWRP na segunda tela da Samsung (antes da boot animation). `/proc/last_kmsg` mostrou `Kernel panic - not syncing: Attempted to kill init!` após `/system/bin/secilc` retornar `status 254` em `/system/etc/selinux/plat_sepolicy.cil:85989`.
- **Causa raiz:** em `core_unica/mods/prophide/customize.sh`, 4 substituições `sed` (`s/))/prophide_exec ))/` / `s/))/prophide ))/`) não tinham espaço antes do nome do tipo e acabaram colando `prophide`/`prophide_exec` nas declarações `unica_ota` já inseridas em `plat_sepolicy.cil` (corrompendo 5 linhas: `unica_otaprophide`, `unica_ota_execprophide_exec`, `unica_ota_stagedprophide_exec`).
- **Correção definitiva:** removidas as 4 substituições `sed` frágeis em `core_unica/mods/prophide/customize.sh` e adicionadas declarações CIL aditivas (`(typeattributeset domain (prophide))`, `(typeattributeset exec_type (prophide_exec))`, `(typeattributeset file_type (prophide_exec))`, `(typeattributeset system_file_type (prophide_exec))`). As 5 linhas do `work_dir` também foram corrigidas.
- **Validação pré-flash:** política combinada (`system` + `system_ext` + `product` + `vendor`, `VERS=33.0`) compilada direto no aparelho via `linker64` + `secilc` → **`SECILC_RC=0`** (zero erros, `0` tokens concatenados restantes).
- **Novo ZIP gerado & sideloaded:**
  - **Arquivo:** `/mnt/apps/ALRIGROUP/Releases/UN1CA_Carbon_IX_1.3+_dm1q_GZL3.zip` (symlink em `out/UN1CA_Carbon_IX_1.3+_dm1q_GZL3.zip`, `8.6G`)
  - **SHA-256:** `a26797405d3c83a9c69e63c6abea66a693a5f46442b2c223f1e932740dbd0b1e`
  - **Status:** `ronan_s25u_audio` mantido com `disable` para este boot de validação; `sideload` concluído (`Total xfer: 1.00x`), `cache` formatado e `adb reboot` enviado do modo `recovery`. Após `150s`, o aparelho **não retornou ao TWRP `recovery`** (passou do crash de `init`/`secilc`; aguardando confirmação visual / USB debugging do usuário no Android).

### Build completa assinada com os 4 módulos ativados (`GZL3` — 2026-12-25)
- **`vendors_rezoss/mods_dressroom` (ATIVADO):** portado para `GZL3` renomeando `aod.rl2` → `aod.ql2` e `aod.l49` → `aod.k49` em `generate.py`, `NativeClockRuntime.java`, `OneUi9AodBlur.java` e `0001-Native-runtime.patch` (`0` referências antigas restantes).
- **`vendors_rezoss/mods_viper` (ATIVADO):** baixado `ViPER4Android-RE-v2.1.1.zip` (non-AIDL, SHA-256 verificado `c8f769f9d9f470e47f8278d69615c899d54af3916d10291d853fbd299ee847a2`), `prepare.py` staging OK (`6` configs, `12` arquivos), `ViPER4Android.apk` (`3.7M`) e `libv4a_re.so` (`639K`) presentes.
- **Camera Smooth Zoom `0011` (ATIVADO):** renomeado `0011-Add-opt-in-eased-lens-zoom-transition.patch.disabled` → `.patch` (dry-run limpo nos 5 arquivos de `SamsungCamera.apk`).
- **`carbon_ours/ronan_s25u_audio` (ATIVADO e CORRIGIDO):** `customize.sh` corrigido para aplicar permissões/contextos SELinux por arquivo (`/system/bin/audioserver` → `0 2000 755 u:object_r:audioserver_exec:s0`, `lib64/*` → `0 0 644 u:object_r:system_lib_file:s0`, `etc/*` → `0 0 644 u:object_r:system_file:s0`). `com.android.bt.apex` LHDC continua pulado (test-keys AOSP).
- **Mantidos desativados (conflitam com `ronan_s25u_audio`):** `zz_speaker_profile26`, `zzz_legacy_compression`, `zzz_speaker_streams26`.
- **Verificações pós-build:** `plat_sepolicy.cil` com `0` tokens `prophide` concatenados; `file_context-system` e `fs_config-system` com `/system/bin/audioserver u:object_r:audioserver_exec:s0` (`0 2000 755`).
- **ZIP final assinado (`signapk`, `DEBUG=false`, `aosp_testkey`):**
  - **Arquivo:** `/mnt/apps/ALRIGROUP/Releases/UN1CA_Carbon_IX_1.3+_dm1q_GZL3.zip` (symlink em `out/UN1CA_Carbon_IX_1.3+_dm1q_GZL3.zip`)
  - **Tamanho:** `8.3G`
  - **SHA-256:** `3578e0945d0b175569261b75cdb1ebc5ecd50b6622fbc3f89ea476795ca6012e`

### Novo cliente OTA real em Java (`carbon_ours/carbon_ota/`)
- **Motivação:** o `OtaActivity.smali` herdado apenas abria `https://un1ca-carbon.alri.dev/ota/dm1q.json` no navegador (`ACTION_VIEW`) — não fazia GET/parse do manifesto nem download com progresso.
- **Implementação (`carbon_ours/carbon_ota/java/io/mesalabs/unica/ota/`):**
  - `OtaManifestClient.java`: faz `GET` real em `dm1q.json` (suporta `http://`, `https://` e `file://`), com override de teste sem tocar em produção via **`persist.sys.unica.ota_url`**, e seleção híbrida inteligente (**Delta** se bater `source_datetime`/`source_version`, senão fallback automático para o **Full OTA** mais recente).
  - `OtaDownloader.java`: download em `.part` com progresso em tempo real, cancelamento, validação incremental de **SHA-256**, `fchmod 0640` e `fsync`.
  - `OtaActivity.java`: UI nativa (dark/light) com card do sistema atual, verificação, badge `DELTA`/`FULL`, download com barra de progresso, verificação `trust.der` via `OtaPackage.verify()` existente, staging privilegiado via `unica-ota-stage` (`sys.unica.ota.request`) + reboot pro TWRP, e fallback offline para ZIP local.
- **Pipeline de build:** `carbon_ours/carbon_ota/build_ota_java.sh` (`javac --release 11` → `d8 --min-api 33` → `apktool d` → `smali_out/`), integrado automaticamente no `carbon_ours/carbon_ota/customize.sh`.
- **Verificação:** `build_ota_java.sh` gerou `smali_out/` limpo (sem vazar o stub `OtaPackage.smali`); smoke-test com `apktool b` smaliou todos os 5 `.dex` do `SecSettings.apk` (incluindo `classes4.dex`) sem erros.
- **Servidor OTA local de testes:** criado `carbon_ours/carbon_ota/tools/local_ota_server.py` (suporta modos `hybrid`/`delta`/`full`, `--zip` real ou ZIP dummy com SHA-256 real, reescrita dinâmica de `Host` para funcionar com `adb reverse` ou IP da rede local). Validado com `--self-test` (`SELF_TEST_OK: manifest=2 entries, zip_size=528322, sha256=33122b04...`).
- **Build com o novo cliente OTA:**
  - `SecSettings.apk` recompilado e assinado via `scripts/apktool.sh` (`116M`, `classes4.dex` atualizado).
  - **Arquivo:** `/mnt/apps/ALRIGROUP/Releases/UN1CA_Carbon_IX_1.3+_dm1q_GZL3.zip` (symlink em `out/UN1CA_Carbon_IX_1.3+_dm1q_GZL3.zip`)
  - **Tamanho:** `8.6G`
  - **SHA-256:** `b220695e55b41feaf80a351d9a5d6b914ebe6958e9f61a7c007b793bfbdd8969`
  - **Modo:** Teste (`DEBUG=true`, pronto para sideload + teste com `local_ota_server.py` sem tocar na URL de produção).
- **UI ALRI GROUP & Loading animado:** `OtaActivity.java` redesenhado com tokens monocromáticos de `carbon-un1ca.web` (`#09090B`/`#111114`/`#FAFAFA`), `CarbonScanView` (radar orbital 120Hz, anel circular `%`, varredura esmeralda RSA-4096), redirecionamento nativo de **Configurações → Atualização de software** (`sec_top_level_settings.xml`) e atalho no Carbon Settings (`unica_top_settings.xml`).
- **Overlay dev rápido (KernelSU-Next):** `carbon_ours/carbon_ota/tools/push_secsettings_ksu.sh` envia `SecSettings.apk` + `unica-ota-stage` (`u:object_r:unica_ota_exec:s0`) em ~55s sem rebuildar o ZIP de 8.6 GB.
- **Integração com TWRP Carbon (`dm1q` — contrato `carbon_ota_prep`):**
  - Substituído `unica-ota-stage` pelo nosso binário nativo `carbon_ours/carbon_ota/native/unica-ota-stage.cpp` (compilado via `build_ota_native.sh` com NDK r27c, `aarch64`).
  - Faz stage do ZIP na camada DE (`/data/misc/unica_ota/staged/update.zip`, sem precisar de PIN mesmo para Full OTA de 8 GB+) e grava `/cache/recovery/openrecoveryscript` com `set carbon_ota_mode 1`, `set carbon_ota_show_logs 0`, `cmd /system/bin/carbon_ota_prep ...`, `install ...`, `wipe cache`, `cmd rm -f ...` e `reboot system`.
  - *(Concluído em 2026-12-26: `Carbon_Recovery_dm1q/out/recovery_carbon_dm1q.img` importado para `carbon_ours/recovery_twrp/recovery.img` + splits `recovery.img.00`/`.01`, SHA-256 `fc9e8fbc872210caec22d439bbfbc650c382f2fb911a2cc310d028e5608454da`, e fallback de splits adicionado em `build_full_ota_zip.sh`.)*

### Correção definitiva Issue `#17` (Playback HDR10/HDR10+ e Gravação HDR10+ — 2026-12-26)
- **Playback HDR10/HDR10+ (YouTube 4K 60fps HDR):**
  - *Causa raiz (`services.jar` → `HdrBrightnessModifier`):* `SEC_FLOATING_FEATURE_MMFW_SUPPORT_PHOTOHDR=TRUE` (herdado do S26U em `vendors_rezoss/mods_rezoss/customize.sh`) com `mSDRDimming=0` no `dm1q` exigia ≥ 90% da área total da tela (`2340×1080`), deixando vídeos 16:9 (`1920×1080`, 82,05%) presos em `NO_HDR` / `hdrSdrRatio 1.0`.
  - *Correção:* `SEC_FLOATING_FEATURE_MMFW_SUPPORT_PHOTOHDR=FALSE` para `dm1q|dm2q|dm3q` em `vendors_rezoss/mods_rezoss/customize.sh`, `carbon_ours/camera_hdr_audio_eraser/customize.sh` e `carbon_ours/camera_hdr_audio_eraser/Carbonfile`.
  - *Validação ao vivo:* `mSupportPhotoHdr=false`, `mMode=HBM_HDR`, `hdrSdrRatio 2.3999999` (máximo `2.4`), `Current color mode: DISPLAY_P3 (9)`.
- **Gravação HDR10+ na Câmera (mantendo Log Video `V1.0`):**
  - *Causa raiz (`SamsungCamera.apk` → `Lvc/j;->m()`, `La9/k;->x()/y()`, `Ld9/v.smali`):* `SUPPORT_HLG=true` e `hdr10="false"` nos 7 perfis `60FPS` em `carbon_ours/target_dm1q/camera/camera-feature.xml` faziam a câmera gravar pelo caminho HLG (`Main 10` genérico + `semSetRecordingMode(0)` SDR), gerando pixels 10-bit com tags `bt709` lavadas.
  - *Correção:* removido `SUPPORT_HLG=true` (mantendo `SUPPORT_LOG_VIDEO=true` e `SUPPORT_PREVIEW_LUT=true`) e restaurado `hdr10="true"` nos 7 perfis `60FPS` (igual ao stock `GZL3`).
  - *Validação ao vivo (`ffprobe` em `/sdcard/DCIM/Camera/20261226_150628.mp4`):* `hevc` (`Main 10`, `yuv420p10le`, `60fps`), `color_space=bt2020nc`, `color_transfer=smpte2084`, `color_primaries=bt2020`.
