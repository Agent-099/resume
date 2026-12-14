# Kimsan Veth - Online Resume (Flutter Web)

## Run on your computer

Open this folder in a terminal:

```bash
flutter upgrade
flutter create . --project-name kimsan_resume --platforms web
flutter pub get
flutter run -d chrome
```

`flutter create` only adds the missing `web/` files. It keeps the code in `lib/`.

## Publish on GitHub Pages

1. Create a public repository on GitHub, for example `resume`.
2. In this folder, run (replace `YOUR-USERNAME`):

```bash
git init
git add .
git commit -m "My Flutter resume"
git branch -M main
git remote add origin https://github.com/YOUR-USERNAME/resume.git
git push -u origin main
```

3. On GitHub open **Settings > Pages** and set **Source** to **GitHub Actions**.
4. Open the **Actions** tab and wait for the green check. If the first run
   failed because Pages was not enabled yet, click **Re-run jobs**.

Your site: `https://YOUR-USERNAME.github.io/resume/`

Use `git push` for this. The GitHub web upload can skip the hidden `.github`
folder, which holds the publishing script.

## Edit your information

Everything is in `lib/resume_data.dart`. Add your GitHub and LinkedIn links
there to show their buttons.

Your phone number is left empty and your street address is not included,
because a public site can be read and copied by anyone.
