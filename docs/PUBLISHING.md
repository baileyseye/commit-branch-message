# Publishing Branch Commit Message to JetBrains Marketplace

This guide covers the complete free publishing flow: first upload, listing setup,
signing, review, and later updates.

JetBrains Marketplace does not charge for publishing a free plugin. A JetBrains
Account, a vendor profile, and a plugin ZIP are enough. The plugin uses the MIT
license, so the source repository must be public.

## 0. Before you start

Make sure the repository is public and contains:

- [ ] `LICENSE` (MIT)
- [ ] `README.md`
- [ ] `CHANGELOG.md`
- [ ] `MARKETPLACE.md` (listing text)
- [ ] `src/main/resources/META-INF/pluginIcon.svg`
- [ ] `src/main/resources/META-INF/pluginIcon_dark.svg`
- [ ] a green CI build on GitHub Actions

Replace the placeholder values before publishing if needed:

- `build.gradle.kts` → `vendor.url` (and optionally `vendor.email`)
- `README.md`, `MARKETPLACE.md`, `build.gradle.kts` → GitHub URLs

The plugin ID `com.github.baileyseye.branchcommitmessage` is permanent after the
first public release. Do not change it.

## 1. Create a JetBrains Account and vendor profile

1. Open <https://account.jetbrains.com> and create a JetBrains Account.
2. Sign in at <https://plugins.jetbrains.com>.
3. Open the account menu → **Upload plugin**.
4. Accept the JetBrains Marketplace Developer Agreement.
5. Create a vendor profile with the name `baileyseye` (must match
   `build.gradle.kts` → `vendor.name`).
6. Keep the vendor profile public.

The first plugin upload must be done through the web UI. The Gradle
`publishPlugin` task works only after the plugin exists on Marketplace.

## 2. Generate a signing key

Signing is optional for installation from disk, but recommended for Marketplace.
It prevents the ZIP from being modified between upload and installation.

Run these commands in Git Bash (Git for Windows includes `openssl`) or any shell
with OpenSSL 3:

```bash
mkdir -p certificate
cd certificate

# 1. Encrypted 4096-bit RSA private key
openssl genpkey -aes-256-cbc -algorithm RSA \
  -out private_encrypted.pem \
  -pkeyopt rsa_keygen_bits:4096

# 2. Unencrypted RSA key used by the signer
openssl rsa -in private_encrypted.pem -out private.pem

# 3. Self-signed certificate chain
openssl req -key private.pem -new -x509 -days 365 \
  -out chain.crt \
  -subj "/CN=Branch Commit Message"
```

Keep `certificate/` private. It is already excluded by `.gitignore`.

> Use a long, unique passphrase for `private_encrypted.pem`. Store it in a
> password manager. If you lose the key, you can generate a new one; the
> Marketplace does not require the same key forever.

## 3. Provide the secrets

The build reads secrets from environment variables and never stores them in the
repository.

### PowerShell (Windows)

```powershell
$env:CERTIFICATE_CHAIN = Get-Content .\certificate\chain.crt -Raw
$env:PRIVATE_KEY = Get-Content .\certificate\private.pem -Raw
# Optional: only needed if the private key is encrypted.
# $env:PRIVATE_KEY_PASSWORD = "your-passphrase"
```

### Bash

```bash
export CERTIFICATE_CHAIN="$(cat certificate/chain.crt)"
export PRIVATE_KEY="$(cat certificate/private.pem)"
# export PRIVATE_KEY_PASSWORD="your-passphrase"
```

The Gradle plugin also accepts Base64-encoded values, which is convenient for CI
secrets. Multi-line GitHub Actions secrets work as-is.

## 4. Build the signed plugin

```powershell
.\gradlew.bat clean test signPlugin
```

Expected output:

```text
build/distributions/commit-branch-message-1.0.0-signed.zip
```

If the `-signed.zip` file is missing, `CERTIFICATE_CHAIN` or `PRIVATE_KEY` was
not visible to Gradle. Re-open the terminal after setting environment variables.

Optionally verify the signature:

```powershell
.\gradlew.bat verifyPluginSignature
```

You can also install the signed ZIP locally through **Settings → Plugins →
Install Plugin from Disk...** and check that the plugin works before uploading.

## 5. First upload to Marketplace

1. Sign in at <https://plugins.jetbrains.com>.
2. Account menu → **Upload plugin**.
3. Select the `baileyseye` vendor profile.
4. Upload `build/distributions/commit-branch-message-1.0.0-signed.zip`.
5. Fill in the details:

   | Field | Value |
   | --- | --- |
   | Plugin name | Branch Commit Message (read from `plugin.xml`) |
   | Version | `1.0.0` (read from `plugin.xml`) |
   | License | MIT |
   | Source code URL | https://github.com/baileyseye/commit-branch-message |
   | Category | Version Control |
   | Tags | `VCS` |
   | Pricing | **Free** |
   | Release channel | `default` (Stable) |
   | Contains ads | No |
   | Description | Copy from `MARKETPLACE.md` or use the description from `plugin.xml` |

6. Do **not** add a `<product-descriptor>`; it is only for paid or freemium
   plugins.
7. Submit the plugin for review.

The plugin description supports HTML. It contains a static preview loaded from
the GitHub raw URL
`https://raw.githubusercontent.com/baileyseye/commit-branch-message/main/docs/marketplace/before-after-1200x760.png`,
so push that file to `main` before pasting the description or uploading a new
version. If the description is edited in the Marketplace UI, keep the image URL
pointing to `main`, and set **Always use the description from the plugin page**
in the General Information section so the next upload does not overwrite it.

The Media section is separate. Upload `docs/marketplace/before-after.gif`
(1200 × 760, 7.5 s, loops) as the first screenshot, then
`docs/marketplace/before-after-1200x760.png` as a static fallback. The GIF shows
the empty field, the branch name being inserted, the caret on the body line, and
a short commit body being typed; the static PNG is used in the description and
stays readable in the IDE plugin manager, where embedded remote images may not
load.

## 6. Review and approval

JetBrains reviews new plugins manually. Typical review time is from a few hours to
several days. Watch for email from `marketplace@jetbrains.com` and the plugin
admin page.

Common reasons for delay or rejection:

- the plugin ID, vendor name, or version does not match the uploaded ZIP;
- no license selected, or an open-source license without a public source link;
- the description starts with non-English text or has no clear summary;
- the plugin is not compatible with the declared IDE range;
- the archive contains bundled third-party libraries without permission.

After approval, the plugin appears in **Settings → Plugins → Marketplace** and on
`https://plugins.jetbrains.com/plugin/<id>-branch-commit-message`.

## 7. Later releases

For every new version:

1. Update the version in `build.gradle.kts`:
   ```kotlin
   version = "1.0.1"
   ```
2. Update `CHANGELOG.md` and the `changeNotes` block in `build.gradle.kts`.
3. Run tests and build the signed ZIP:
   ```powershell
   .\gradlew.bat clean test signPlugin
   ```
4. Upload the new ZIP manually, or publish it with Gradle.

### Publish with Gradle

Create a permanent token at <https://plugins.jetbrains.com/author/me/tokens>
(Profile → **My Tokens** → **Generate Token**). The token is displayed only once.

```powershell
$env:PUBLISH_TOKEN = "perm:..."
.\gradlew.bat publishPlugin
```

`publishPlugin` automatically runs `signPlugin` first when signing credentials are
configured. The default release channel is `default` (Stable).

For a beta release, change `channels` in `build.gradle.kts`:

```kotlin
publishing {
    token = providers.environmentVariable("PUBLISH_TOKEN")
    channels = listOf("beta")
}
```

Users must add `https://plugins.jetbrains.com/plugins/beta/list` as a custom
plugin repository to receive beta updates.

## 8. Optional: verify compatibility

Run the IntelliJ Plugin Verifier before a release:

```powershell
.\gradlew.bat verifyPlugin
```

Reports are written to `build/reports/pluginVerifier`. The verifier may report
internal API usages; investigate them before publishing a new IDE major version.
For a first release, the important checks are that the plugin loads, the Commit
tool window works, and the plugin is compatible with the declared `sinceBuild`.

## 9. Optional: publish from GitHub Actions

Keep the token and signing key in GitHub repository secrets:

- `PUBLISH_TOKEN`
- `CERTIFICATE_CHAIN`
- `PRIVATE_KEY`
- `PRIVATE_KEY_PASSWORD` (optional)

Then add a workflow step after the build:

```yaml
- name: Publish to JetBrains Marketplace
  if: startsWith(github.ref, 'refs/tags/v')
  env:
    PUBLISH_TOKEN: ${{ secrets.PUBLISH_TOKEN }}
    CERTIFICATE_CHAIN: ${{ secrets.CERTIFICATE_CHAIN }}
    PRIVATE_KEY: ${{ secrets.PRIVATE_KEY }}
    PRIVATE_KEY_PASSWORD: ${{ secrets.PRIVATE_KEY_PASSWORD }}
  run: ./gradlew publishPlugin
```

Tag a release only after the version in `build.gradle.kts` is updated. Never
publish the same version twice.

## 10. Troubleshooting

| Problem | Fix |
| --- | --- |
| `download.jetbrains.com` returns HTTP 451 | Build with `-PlocalIdePath="C:/path/to/IntelliJ IDEA"` |
| `signPlugin` is skipped | Check `CERTIFICATE_CHAIN` and `PRIVATE_KEY`; restart the terminal |
| `publishPlugin` returns 401/403 | Regenerate `PUBLISH_TOKEN`; ensure it is a permanent token |
| Version already exists | Bump `version`; Marketplace rejects duplicate versions |
| Plugin is not visible in search | Wait for approval; check the plugin admin page status |
| Plugin does not load | Check `idea-version since-build` and the IDE build number |
| Upload rejected for license | Select MIT and provide the public source URL |

## Cost summary

| Item | Cost |
| --- | --- |
| JetBrains Account | Free |
| Vendor profile | Free |
| Plugin review | Free |
| Signing key (self-signed) | Free |
| Publishing a free plugin | Free |
| Hosting the source on GitHub | Free |

JetBrains takes no commission for free plugins because there is no sale.
Optional donations can be configured later in the plugin admin panel.
