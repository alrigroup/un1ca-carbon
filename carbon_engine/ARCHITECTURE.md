# Carbon Engine — Arquitetura Declarativa (estilo Make / Kbuild)

Sem "v2": um único **`carbon_engine`** que funciona como o **`make` do C** para compilar, editar, assinar, gerar OTA e publicar ROMs Android.

## 1. Ideia central (Root → Subpastas → Ledger & Logs automáticos)

1. O `carbon-engine` lê **um único arquivo raiz** (`Carbonfile` na raiz do repositório).
2. O `Carbonfile` raiz declara:
   - metadados da ROM (`name`, `version`, `target`, `base_pda`, `sdk`),
   - políticas globais (`keys`, `kernel`, `ota`, `release`),
   - **`ORDER` / `ROOT_FOLDERS`**: quais pastas raiz existem e **exatamente em que ordem** cada camada roda.
3. Dentro de **cada subpasta** existe o seu próprio `Carbonfile` declarando **o que ela faz** (copy, remove, prop, floating_feature, smali_patch, binary_patch, script legado, dependências e saída).
4. O `carbon-engine` varre tudo, monta o **DAG** (detecta ciclos), calcula o **fingerprint SHA-256** de cada nó, consulta o **Ledger SQLite WAL**, executa só o que mudou (em paralelo com OOM Guard) e **grava automaticamente**:
   - logs estruturados (`out/logs/build_engine.log` + log por nó),
   - fingerprint composto e métricas de tempo/cache no `ledger.db`,
   - `out/build_manifest.json` (SLSA/SBOM),
   - `out/build_forensic_audit.log`,
   - `out/dm1q.json` (OTA) e `.sha256` (release).

## 2. Exemplo do `Carbonfile` Raiz (controle de ordem)

```ini
# /Carbonfile — Orquestrador raiz (lido pelo carbon-engine)

[rom]
name      = UN1CA Carbon
edition   = IX
version   = 1.3
target    = dm1q
base_pda  = S911BXXSAGZL3
sdk       = 37

[paths]
fw_dir    = out/fw/SM-S911B_OXM
work_dir  = out/work_dm1q
out_dir   = out/releases
keys_dir  = carbon_ours/security_keys

[signing]
profile   = OFFICIAL_CARBON_KEYS
ota_trust = carbon_ours/carbon_ota/ota/trust.der

[ota]
channel      = stable
manifest_url = https://un1ca-carbon.alri.dev/ota/dm1q.json
hosting      = gdrive

# Pastas raiz e ordem exata de execução (igual ao SUBDIRS de um Makefile)
[order]
10_core    = core_unica
20_target  = carbon_ours/target_dm1q
30_vendors = vendors_rezoss, vendors_npl
40_carbon  = carbon_ours
```

## 3. Exemplo de `Carbonfile` dentro de uma pasta pai (`carbon_ours/Carbonfile`)

```ini
# /carbon_ours/Carbonfile — lista os módulos desta pasta raiz em ordem

[subdirs]
01 = telemetry_debloat
02 = branding_settings
03 = camera_hdr_audio_eraser
04 = bootanimation
05 = kernel_engine
06 = carbon_ota
07 = zz_speaker_profile26
08 = zzz_legacy_compression
09 = zzz_speaker_streams26
# disabled: ronan_s25u_audio  (aguarda calibração dm1q GZL3 + re-assinatura LHDC)
```

## 4. Exemplo de `Carbonfile` de um módulo (`carbon_ours/camera_hdr_audio_eraser/Carbonfile`)

```ini
[module]
id      = camera_hdr_audio_eraser
author  = ALRI Development
targets = dm1q
depends = 20_target

# Edições nativas (sem bash solto) — cada op vira nó no DAG com fingerprint próprio
[floating_feature]
SEC_FLOATING_FEATURE_MMFW_SUPPORT_HDR10_PLUS     = TRUE
SEC_FLOATING_FEATURE_LCD_SUPPORT_HDR10_PLUS      = TRUE
SEC_FLOATING_FEATURE_CAMERA_SUPPORT_HDR10_PLUS   = TRUE
SEC_FLOATING_FEATURE_CAMERA_CONFIG_LOG_VIDEO     = V1.0
SEC_FLOATING_FEATURE_GALLERY_SUPPORT_LOG_CORRECT_COLOR = TRUE

[copy]
payload/system -> system/system   uid=0 gid=0 mode=0644 selabel=u:object_r:system_file:s0
```

## 5. Fluxo automático do `carbon-engine`

```mermaid
flowchart TD
    A["carbon-engine build"] --> B["Lê /Carbonfile (ordem + configs globais)"]
    B --> C["Descobre */Carbonfile em cada ROOT_FOLDER"]
    C --> D["Monta DAG (ordem + depends) & detecta ciclos"]
    D --> E["Calcula Fingerprint SHA-256 de cada nó\n(inputs + patches + env + toolchain)"]
    E --> F{"Cache HIT no ledger.db?"}
    F -- "Sim" --> G["SKIP (0s) + registra economia no log"]
    F -- "Não" --> H["Executa nó (ProcessSupervisor + OOM Guard + staging atômico)"]
    H --> I["Commit no ledger.db + Log estruturado + Forensic Audit"]
    G --> J["Empacota imagens (EROFS/Brotli) & assina ZIP"]
    I --> J
    J --> K["Gera build_manifest.json + .sha256 + dm1q.json (OTA)"]
```

## 6. Status Implementado (2026-12-25)

### Subcomandos ativos no `carbon-engine`
- `plan` — lê `/Carbonfile` e toda a árvore `[order]` / `[subdirs]`, exibindo módulos `[CARBONFILE]`, `[UN1CA-SH]` (`customize.sh`), `[DISABLED]` e `[CONTAINER]`.
- `plan --dump-recipe` — exporta o `RecipeManifest` linearizado como JSON limpo (sem banner) para auditoria/checagem de paridade.
- `doctor` — verifica ferramentas CLI, espaço livre, `fw_dir`, `trust.der` e perfil de chaves (sem nunca imprimir chaves privadas).
- `recipe` — executa o `/Carbonfile` hierárquico por padrão (suporta `--json` para o `carbon_engine/Carbonfile.json` legado).
- `ota-manifest` — gera o manifesto OTA JSON (`dm1q.json`).

### Sintaxe das seções nativas suportadas
- `[module]`: `id`, `name`, `category`, `author`, `targets`, `compat`, `if`.
- `[subdirs]`: ordem de subpastas filhas (recursivo).
- `[copy]`: `id | src -> dst [uid=N gid=N mode=0MMM selabel=...] [| cat=...] [| if=...]` *(também aceita `src -> dst` sem `id |`)*.
- `[delete]`: `id | path [| cat=...] [| if=...]`.
- `[prop]`: `id | key = value [| file=...] [| cat=...] [| if=...]`.
- `[floating_feature]`: `id | KEY = VALUE [| file=...] [| cat=...] [| if=...]` *(também aceita `KEY = VALUE` sem `id |`)*.
- `[apk_patch]`: `id | apk | patch [| cat=...] [| if=...]`.
- `[script]`: `id | executable [| arg1 | arg2 ...] [| cat=...] [| if=...]`.

### Cobertura atual
- **Paridade 181/181 verificada** contra `carbon_engine/Carbonfile.json` (0 duplicados, 0 faltando, 0 divergências).
- **9 módulos nativos (`187` passos declarativos)** + **9 módulos `customize.sh` (UN1CA-compat)**.
- **Testes unitários:** `./carbon_engine/build/test_engine` — 7/7 PASSED.
