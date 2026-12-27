# macOS and GitLab setup (2026-12-26)

## Required: R and Git
Initial project intentionally uses no non-base R dependencies, no Python, no Go, no database, no network APIs. Existing Mac: Apple Silicon, macOS 14 (Sonoma); Git and Homebrew available when checked, but Rscript not found. Recommended: signed CRAN arm64 R 4.6.2 package (CRAN currently lists macOS 14+ support). Visit https://cran.r-project.org/bin/macosx/ and download R-4.6.2-arm64.pkg or a newer compatible approved R version; verify that the downloaded package is signed using:
```sh
pkgutil --check-signature ~/Downloads/R-4.6.2-arm64.pkg
open ~/Downloads/R-4.6.2-arm64.pkg
# Follow the installer; then open a fresh shell
Rscript --version
Rscript --vanilla -e 'print(R.version.string); print(R.version$arch)'
git --version
```
If you already installed a separate R, use one chosen runtime consistently; don't mix CRAN framework and Homebrew executables. Homebrew alternative: `brew install r` (https://formulae.brew.sh/formula/r). Sonoma currently lacks a listed Apple Silicon bottle on that formula page, so CRAN package is preferable. If Rscript isn't on PATH after installation, check /Library/Frameworks/R.framework/Resources/bin/Rscript; use explicitly or add its bin directory to PATH. No need for RStudio, XQuartz, Fortran, Xcode or renv for M0/M1.

## Execute and qualify
```sh
cd mentor-market-research
Rscript --vanilla tests/test.R
Rscript --vanilla run.R
ls -l results/
# archive this run, or run again to a different directory
Rscript --vanilla run.R results-02
```
Do not declare runtime qualification complete unless commands succeed; preserve session-info.txt and the test console receipt. No model execution or system installation was performed by the author in the unavailable runtime environment.

## Suggested later dependencies ONLY for M2+ or publication
- Quarto open-source publishing: https://quarto.org/docs/getting-started/installation.html (macOS pkg, or `brew install --cask quarto` if compatible). Check `quarto --version`; use your existing VSCodium or editor.
- R package version locking: `Rscript --vanilla -e 'install.packages("renv", repos="https://cloud.r-project.org")'`, then in the research repo `R -q -e 'renv::init()'`. Review the changes, snapshot installed dependencies, commit the lockfile only when adopting packages. Not necessary yet; avoid changing the frozen preregistration.
- Stan: https://mc-stan.org/cmdstanr/articles/cmdstanr.html. When ready, check `xcode-select -p`; if Command Line Tools absent, use `xcode-select --install`. Install from R:
```r
install.packages("cmdstanr",
  repos=c("https://stan-dev.r-universe.dev", "https://cloud.r-project.org"))
cmdstanr::check_cmdstan_toolchain()
cmdstanr::install_cmdstan()
cmdstanr::cmdstan_version()
```
Pin exact CmdStan and R package versions in the later qualified environment. Optional later packages: posterior, bayesplot, loo, survival, ggplot2. DuckDB only if data volume or joins justify it. No model-fitting packages are installed/used in this bundle.

## Private GitLab custody and freeze
Create a **private empty** GitLab project (do not initialise README remotely if importing this tree). Unzip the bundle and inspect all files. If GitLab project already exists, clone it and import source files via an agreed branch rather than overwrite existing history.
```sh
cd mentor-market-research
git init -b main
git add README.md protocol docs data config R tests run.R Makefile .gitignore .gitlab-ci.yml
git diff --cached --stat
git diff --cached --check
git status --short
git commit -m "Research protocol draft and M0-M1 conditional model"
git remote add origin git@gitlab.example.org:GROUP/PROJECT.git
git push -u origin main
```
Replace the remote with your actual private GitLab SSH URL. If main is protected or already exists, use a review branch/MR according to your normal policy. Do not copy raw confidential data into Git, even private Git; .gitignore is not a security boundary. Restrict CI artifacts and repository access. Do not enable public Pages. 
After independent review, before prospective recruitment/outcome inspection, freeze exact content: review protocol, preserve date and changes, record hash, optionally use your signing setup:
```sh
shasum -a 256 protocol/PREREGISTRATION-v0.1.0.md
git rev-parse HEAD
git tag -a prereg-v0.1.0 -m "Reviewed protocol frozen before prospective confirmatory data"
git push origin prereg-v0.1.0
```
Use a signed tag (`git tag -s`) instead of annotated if appropriate signing key is set up. Store exact commit, tag and SHA in independent timestamped custody if possible; a private tag is not public registration. Protocol version already discloses prior transcript exposure. Later changes on a separate commit and dated deviation log. 
The CI template uses Rocker version-tag syntax with 4.6.2. Exact registry tag/digest and runner architecture have NOT been tested; first verify the image is available, then pin its digest for reproducibility. A shell runner needs R installed and may ignore image. CI only runs read-only model code with non-confidential bundled inputs; no deployment or network collection. 
