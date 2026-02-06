# Connectivity Aware Flutter App

## Saul Goodman
## Jimmy McGill
This is a Flutter project that demonstrates how to detect slow or offline internet connections and notify the user with a banner.

## Features

- **Connectivity Status:** The app continuously monitors the internet connectivity status.
- **Status Banners:**
  - A **red banner** is displayed at the bottom of the screen when the internet connection is **offline**.
  - An **orange banner** is displayed when the internet connection is **slow**.
- **Wrapper Widget:** The connectivity detection logic is wrapped in a `ConnectivityBannerWrapper` widget, making it easy to integrate into any Flutter app.

## How it works

The app uses the `connectivity_plus` package to listen for connectivity changes. It also periodically checks the connection by making a request to `google.com/generate_204`.

- If the device is offline, the status is set to `offline`.
- If the request to Google takes longer than 2 seconds, the status is set to `slow`.
- Otherwise, the status is `online`.

The `ConnectivityBannerWrapper` widget listens to the connectivity status stream and displays a `SnackBar` with the appropriate color and message.
