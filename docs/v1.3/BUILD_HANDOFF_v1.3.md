# UN1CA Carbon IX v1.3 — Guia de Build & Handoff (PC com Chaves)

Este guia resume tudo que já está aplicado na branch local `dev-carbon-ix-v1.3` e os passos exatos para **extrair a base `S911BXXSAGZL3`, calibrar o módulo de áudio do Ronan, gerar as chaves OTA, compilar, assinar e validar no aparelho `dm1q`**.

---

## 1. Pré-requisitos no PC de Build
- Ferramentas UN1CA padrão (`apktool`, `aapt2`, `adb`, `erofs`/`mkfs.erofs`, `lpmake`, `avbtool`, `samloader`/FUS, `python3`, `cmake`, `gcc`/`g++`, `llvm-objdump` ou `objdump`).
- Chaves oficiais em `carbon_ours/security_keys/` (`OFFICIAL_CARBON_KEYS`, `aosp_platform.x509.pem`, etc.).
- *(Opcional para o Depth Engine do Dressroom-Advanced)*: Android NDK `28.2.13676358`, SDK `37`, QAIRT `2.52.0.261104` e modelo `da2s_518_a16w8_sm8550.dlc`. Se não estiverem presentes, `mods_dressroom/integrate.sh` apenas emite aviso e continua o build normalmente.
- **Checagem rápida antes de compilar:**
  ```bash
  ./carbon_engine/build/carbon-engine doctor   # ferramentas, disco, firmware, trust.der e perfil de chaves
  ./carbon_engine/build/carbon-engine plan     # árvore /Carbonfile (módulos nativos + compat customize.sh)
  ```

---

## 2. Preparação da Base & Chaves antes de Compilar

### 2.1. Extrair a base `S911BXXSAGZL3` (`SM-S911B/OXM`)
```bash
source core_unica/buildenv.sh dm1q
./scripts/download_fw.sh
./scripts/extract_fw.sh
```
*(Confirme que o firmware extraído corresponde a `S911BXXSAGZL3` / SW REV A.)*

### 2.2. Gerar `trust.der` da OTA a partir de `OFFICIAL_CARBON_KEYS`
```bash
python3 carbon_ours/carbon_ota/ota/ota_metadata.py key
```
Isso gera `carbon_ours/carbon_ota/ota/trust.der` usando a chave oficial da ALRI GROUP. Sem esse arquivo, `carbon_ota/customize.sh` pula o patch `0004-Add-OTA-Updater.patch` para não embutir chave placeholder.

### 2.3. Calibrar os módulos de áudio do **Ronan** (`dm1q` / `S911BXXSAGZL3`)
> **Créditos na release:** Ronan (`zz_speaker_profile26`, `zzz_legacy_compression`, `zzz_speaker_streams26`).

Os 3 módulos estão propositalmente travados até serem calibrados contra os arquivos **stock do `dm1q` (`S911BXXSAGZL3`)**:
```bash
# Linka unica/mods/ (ou use ./make_carbon.sh quando os arquivos estiverem prontos)
python3 carbon_ours/zz_speaker_profile26/calibrate_dm1q_gzk4.py \
  --fw-dir "$FW_DIR/SM-S911B_OXM"
```
- O calibrador extrai `SoundBoosterParam.txt`, `lib_SoundBooster_ver1100.so` (32/64-bit), `libcorefx.so` e `stage_policy.conf` stock da `GZL3`, localiza `SoundBooster_Legacy::SetPar` e o seletor `mode1` no `libcorefx.so` em `calibration_report.json` e gera os `payload/` + `changes.json` finais.
- *(Se quiser pular o mod do Ronan em algum teste rápido, crie o arquivo `disable` dentro de `zz_speaker_profile26`, `zzz_legacy_compression` e `zzz_speaker_streams26`.)*
- **Novo kit `carbon_ours/ronan_s25u_audio/` (2026-12-25, créditos: @Ronan):** extraído com `payload/` (40 arquivos), `lhdc/payload/` (`com.android.bt.apex`), `lhdc/source/` (`lhdc.patch` + scripts Python), `tools/` e `reference/` (checksums verificados). Já está linkado em `make_carbon.sh` com `disable` ativo por segurança até adaptar/calibrar de `dm3q` para `dm1q` (`S911BXXSAGZL3`) e reassinar o `com.android.bt.apex` LHDC com `OFFICIAL_CARBON_KEYS` (o prebuilt usa AOSP test-keys).

---

## 3. Seleção de Kernel & PIF/TEE (Opcional por Env Var)
- **Kernel padrão atual:** `CARBON_KERNEL_PROVIDER=gorhanhee` (`5.15.220` em `carbon_ours/kernel_gorhanhee/`).
- **Novo kernel `s23-ksu-next` (`5.15.226`, fixes WoWLAN/MHI PCIe/F2FS):**
  ```bash
  CARBON_KERNEL_PROVIDER=s23-ksu-next CARBON_KERNEL_OFFLINE=true ./make_carbon.sh
  ```
  *(Nota: também há `5.15.227` em `Rezoss-Reza/s23-ksu-next` release `experimental_build-47501624119` de 2026-12-05 caso queira atualizar o zip em `carbon_ours/kernel_engine/ksu-next/` com `CARBON_KERNEL_OFFLINE=false`.)*
- **TEE Simulator (`95100e3`):** portado em `core_unica/mods/tee-simulator/` com `disable` ativo por padrão para não colidir com `core_unica/mods/keybox/`. Para ativar, adicione `core_unica/mods/keybox/disable` e remova `core_unica/mods/tee-simulator/disable`.

---

## 4. Compilação da ROM & Manifesto OTA
```bash
# Build padrão (UN1CA Carbon orchestrator)
./make_carbon.sh

# Gerar manifesto OTA JSON após gerar o ZIP assinado
# (.zip hospedado no Google Drive; dm1q.json + .sha256 + manifest no GitHub e un1ca-carbon.alri.dev)
./carbon_engine/build/carbon-engine ota-manifest \
  -t dm1q \
  -z out/UN1CA_Carbon_IX_1.3_dm1q_GZL3.zip \
  -o out/dm1q.json \
  --url "<URL_GOOGLE_DRIVE_DO_ZIP>" \
  --manifest-url "https://un1ca-carbon.alri.dev/ota/dm1q.json" \
  --rom-version "IX-v1.3"
```

### Notas sobre Ports do Rezoss (`SecSettings`, `bootsound`, Economia Máxima & Troubleshooting)
- **Portados em `carbon_ours/branding_settings/` e `vendors_rezoss/mods_rezoss/`:**
  - Controller do **Dynamic Island (`0007`)** e **ViPER4Android (`0016`)** no menu UI Settings (`unica_ui_settings.xml`, condicionais à presença de `mods/island` e `mods/viper`).
  - **Menu Troubleshooting (`0014`) + M3 Expressive UI kit (`0020`)** integrado no **Carbon Settings** (`unica_top_settings.xml`), com worker `/system/bin/unica-troubleshooting`, `unica_troubleshooting.rc`, SELinux policy (`install-policy.py`), `compile-catalog.py` (61 entradas / 115 regras root) e `registry.py` (63 targets HMA/PIF) adaptados à árvore UN1CA Carbon. *(Nota: `PrivateLM` é opcional; o Troubleshooting funciona normalmente e apenas avisa se o usuário tocar em "Ask Ai" sem `com.orailnoor.privatelm` instalado.)*
  - **Economia Máxima (`SmartManagerCN.apk.00/.01` + `0001-Add-optional-Maximum-essential-app-switches.patch` + `services.jar/0004-Allow-selected-Maximum-essential-app-suspension.patch`):** switches opcionais de suspensão de apps essenciais na Economia Máxima do Device Care / Smart Manager CN.
  - Toggle de som no desligamento (`bootsound/services.jar/0001-Honor-power-sound-toggle-on-shutdown.patch`).
- **Não portados por incompatibilidade factual ou sobreposição:** `0003-Add-Battery-Saving-controls` (sobrepõe ao `carbon_power_engine`), `scheduled-power-on` (travado em `dm3q` / `sec_pon_alarm.ko` e dependente de M3 + SDK/NDK externos) e `native-now-nudge 0015/0016` (usa `OdiGatewayClient`/`detectOverOdi` ausentes no `SamsungSmartSuggestions.apk` local; mantidos `0024` e `0027`).

---

## 5. Checklist Obrigatório de Testes no `dm1q` antes de Lançar
- [ ] **Boot & Flash:** instalação limpa + *dirty flash* sobre `v1.2.1` sem bootloop / Rescue Party.
- [ ] **Boot Animation Samsung:** confirmar fonte `Samsung Sharp Sans` e piscar mais lento (`24 fps`, ciclo `1.75s`).
- [ ] **Galaxy Store & AI Search:** confirmar que *Personal Data Intelligence* e *Samsung Intelligence Service* não ficam mais travados na loja, `com.samsung.android.ssco` (`SemanticSearchCore`) carregado em `pm list packages` com permissões `INTERACT_ACROSS_USERS*` concedidas, e busca no Finder/Settings funcionando.
- [ ] **HDR10+ & Wide Color Gamut (Issue `#17`):** `Wide Color Gamut: true`, `hdrSdrRatio` dinâmico no playback HDR10/HDR10+ e gravação HDR10+ sem vídeo lavado.
- [ ] **Câmera, Log Video & Audio Eraser:** Wide/UW/Tele/Selfie/Pro Video/Log Video (`V1.0`) e Audio Eraser/Log Color Correct na Galeria sem crash nem denial SELinux.
- [ ] **Lockscreen & UI:** Dressroom-Advanced + Dynamic Island / Now Bar sem crash no `SystemUI`/`AODService`.
- [ ] **Áudio:** ViPER4Android + módulos do Ronan em speaker (inclusive 90%–100% sem distorção), chamadas e Bluetooth.
- [ ] **Bateria / Debloat / Kernel / PIF:** confirmar ausência de `com.facebook.appmanager` / serviços Meta, estabilidade Wi-Fi/5G, e `MEETS_STRONG_INTEGRITY`.

---

## 6. Padrão de Segurança & Transparência ao Publicar a Release
1. **Chaves separadas & offline:** assinar OTA com `unica_ota.pem` offline (separada de `platform.pk8` e da chave GPG de tags Git); o servidor `10.7.7.0` (`un1ca-carbon.alri.dev`) **nunca** armazena chave privada, apenas serve `dm1q.json` e o ZIP assinado. Manter anti-rollback por `timestamp`.
2. **Auditabilidade por release:** publicar a partir de tag assinada (`git tag -s IX-v1.3`), anexando `build_manifest.json` + diff de arquivos modificados/adicionados entre versões (APKs, `.so`, `init.rc`, `privapp-permissions`, SELinux) e `SHA-256` de prebuilts.
3. **Anti-ataque direcionado:** publicar o `SHA-256` oficial simultaneamente em `un1ca-carbon.alri.dev/ota/dm1q.json`, `/releases`, GitHub Releases e **Sigstore / Rekor** (log público imutável).
4. **Zero update silencioso:** o updater apenas notifica e exige confirmação explícita do usuário exibindo changelog e `SHA-256`.
