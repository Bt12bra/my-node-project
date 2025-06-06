# GitHub Actions Deployment Workflow

This project demonstrates a **Continuous Integration and Continuous Deployment (CI/CD)** pipeline using **GitHub Actions** to deploy a static website to **GitHub Pages**.

## Overview
- The repository contains a simple `index.html` file that displays "Hello, GitHub Actions!".
- A GitHub Actions workflow (`deploy.yml`) automatically deploys changes to `index.html` to GitHub Pages whenever a push is made to the `main` branch.
- The deployed website is accessible at `https://<username>.github.io/gh-deployment-workflow/`.

## How It Works
1. Any push to the `main` branch that modifies `index.html` triggers the workflow.
2. The workflow checks out the repository, sets up the environment, and deploys the static files to GitHub Pages using the `peaceiris/actions-gh-pages` action.
3. The deployed site is available on GitHub Pages.

## Setup Instructions
1. Create a repository named `gh-deployment-workflow`.
2. Add the `index.html`, `README.md`, and `.github/workflows/deploy.yml` files.
3. Enable GitHub Pages in the repository settings (under **Settings > Pages**):
   - Set the source to the `gh-pages` branch.
4. Push changes to the `main` branch to trigger the workflow.

## Stretch Goal
To make this project more practical, you can extend it by:
- Using a static site generator like **Jekyll**, **Hugo**, or **Astro** to create a more complex site (e.g., a personal portfolio).
- Update the workflow to build the site using the chosen generator before deploying.

## License
MIT License
