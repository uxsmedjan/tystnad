# Security and privacy

Please use GitHub's private vulnerability reporting feature for security
issues. If the feature is unavailable, contact the maintainer privately.
Never include unredacted screenshots or private window titles. A minimal,
synthetic example is preferable.

## Trust boundaries

- The app observes when Music starts and quits, and asks new Music processes
  to quit while blocking is on. It never force-quits an app.
- It needs no Accessibility or screen recording permission, and it does not
  intercept media keys.
- The app has no server, account, analytics or update check. It stores its
  settings in the local preferences.
- The build uses an ad hoc signature. Build from a checkout you control.
