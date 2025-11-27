# Push-to-GitHub helper script (PowerShell)
# Usage: Run in project root with elevated privileges if needed.
# This script checks for git & gh, initializes a repo (if needed), commits, and attempts to create a public repo named `aa` and push.

param(
  [string]$RepoName = 'aa',
  [switch]$Public = $true
)

function Check-Command($name) {
  return (Get-Command $name -ErrorAction SilentlyContinue) -ne $null
}

Write-Host "Checking environment..."
$hasGit = Check-Command git
$hasGh = Check-Command gh

if (-not $hasGit) {
  Write-Host "Git is not installed or not in PATH. Please install Git for Windows: https://git-scm.com/download/win" -ForegroundColor Yellow
  exit 1
}

if (-not $hasGh) {
  Write-Host "GitHub CLI (gh) is not installed. Recommended for creating the repo automatically. Install: https://cli.github.com/" -ForegroundColor Yellow
  Write-Host "You can still push to a remote manually after creating the repo on GitHub.com." -ForegroundColor Yellow
}

# Initialize git repo if missing
if (-not (Test-Path .git)) {
  Write-Host "Initializing git repository..."
  git init
} else {
  Write-Host ".git already exists. Skipping git init."
}

# Create initial commit if none
$hasCommit = (git rev-parse --verify HEAD) 2>$null
if (-not $hasCommit) {
  git add --all
  git commit -m "Initial commit"
  Write-Host "Committed all files."
} else {
  Write-Host "Repository already has commits. Skipping initial commit."
}

if ($hasGh) {
  $visibility = if ($Public) { '--public' } else { '--private' }
  Write-Host "Attempting to create GitHub repo '$RepoName' and push (you may be prompted to authenticate)..."
  gh repo create $RepoName $visibility --source=. --remote=origin --push --confirm
  if ($LASTEXITCODE -eq 0) {
    Write-Host "Repository created and pushed successfully." -ForegroundColor Green
    gh repo view --web
    exit 0
  } else {
    Write-Host "gh repo create failed (exit $LASTEXITCODE). You may need to authenticate: run 'gh auth login' and re-run this script." -ForegroundColor Red
    exit 1
  }
} else {
  Write-Host "No gh CLI: Please create repository 'aa' on GitHub.com (public). Then add remote and push manually:" -ForegroundColor Yellow
  Write-Host "  git remote add origin https://github.com/<YOUR_USERNAME>/aa.git" -ForegroundColor Cyan
  Write-Host "  git branch -M main" -ForegroundColor Cyan
  Write-Host "  git push -u origin main" -ForegroundColor Cyan
  exit 0
}
