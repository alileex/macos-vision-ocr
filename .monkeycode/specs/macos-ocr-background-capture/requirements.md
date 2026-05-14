# Requirements Document

## Introduction

The macOS OCR Background Capture feature turns the existing command-line OCR capability into a resident macOS application. The application runs in the background, listens for a global keyboard shortcut, lets the user capture a screen region, recognizes text through Apple's Vision OCR APIs, and writes the recognized text to the system clipboard.

## Glossary

- **OCR Utility**: The macOS application that provides background capture and OCR clipboard functionality.
- **Global Shortcut**: A keyboard shortcut captured by the OCR Utility while the utility is running in the background.
- **Capture Region**: The screen area selected by the user for OCR processing.
- **Recognition Result**: The text output produced by the OCR engine from a captured image.
- **Clipboard**: The macOS pasteboard used for text copy and paste operations.
- **Menu Bar Item**: The status item shown in the macOS menu bar while the OCR Utility is running.

## Requirements

### Requirement 1: Background Resident Utility

**User Story:** AS a macOS user, I want the OCR Utility to run in the background, so that OCR capture is available without keeping a terminal window open.

#### Acceptance Criteria

1. WHEN the user launches the OCR Utility, the OCR Utility SHALL start a background macOS application session.
2. WHILE the OCR Utility is running, the OCR Utility SHALL provide a Menu Bar Item with access to status and quit controls.
3. WHEN the user chooses quit from the Menu Bar Item, the OCR Utility SHALL terminate the background application session.
4. IF the OCR Utility cannot initialize background services, the OCR Utility SHALL present an actionable error message to the user.

### Requirement 2: Global Shortcut Trigger

**User Story:** AS a macOS user, I want to press a keyboard shortcut to start OCR capture, so that text extraction is available from any application context.

#### Acceptance Criteria

1. WHEN the user presses the configured Global Shortcut, the OCR Utility SHALL start the screen region capture flow.
2. WHILE a capture flow is active, the OCR Utility SHALL ignore additional Global Shortcut events until the active flow completes or cancels.
3. WHEN the user opens shortcut settings, the OCR Utility SHALL allow the user to view and change the Global Shortcut.
4. IF the configured Global Shortcut conflicts with another registered shortcut, the OCR Utility SHALL communicate the registration failure and keep the previous working shortcut active.

### Requirement 3: Screen Region Capture

**User Story:** AS a macOS user, I want to select an area of the screen after pressing the shortcut, so that OCR runs only on the content I choose.

#### Acceptance Criteria

1. WHEN the capture flow starts, the OCR Utility SHALL show a screen overlay that supports drag selection of a Capture Region.
2. WHEN the user completes a valid Capture Region selection, the OCR Utility SHALL create an image from the selected screen area.
3. WHEN the user cancels capture with Escape, the OCR Utility SHALL close the capture overlay and preserve the current Clipboard content.
4. IF the selected Capture Region is below the minimum supported size, the OCR Utility SHALL cancel OCR processing and present a short failure notification.

### Requirement 4: OCR Recognition

**User Story:** AS a macOS user, I want selected screenshots to be recognized with macOS OCR, so that text from images becomes editable text.

#### Acceptance Criteria

1. WHEN the OCR Utility receives a captured image, the OCR Utility SHALL run text recognition using Apple's Vision framework.
2. WHEN recognition completes successfully, the OCR Utility SHALL combine recognized text lines into a plain-text Recognition Result.
3. WHEN recognition languages are configured, the OCR Utility SHALL apply the configured languages to the Vision recognition request.
4. IF recognition completes with no text observations, the OCR Utility SHALL notify the user that no text was detected.

### Requirement 5: Clipboard Output

**User Story:** AS a macOS user, I want recognized text to be copied automatically, so that I can paste it into the active application.

#### Acceptance Criteria

1. WHEN the OCR Utility produces a non-empty Recognition Result, the OCR Utility SHALL write the Recognition Result to the Clipboard as plain text.
2. WHEN Clipboard writing succeeds, the OCR Utility SHALL notify the user that OCR text was copied.
3. IF Clipboard writing fails, the OCR Utility SHALL present an actionable error message and preserve the Recognition Result in the OCR Utility session state.
4. WHILE the Recognition Result is available in session state, the OCR Utility SHALL allow the user to copy the latest Recognition Result again from the Menu Bar Item.

### Requirement 6: macOS Permissions

**User Story:** AS a macOS user, I want clear permission guidance, so that I can enable screen capture and accessibility features required by the utility.

#### Acceptance Criteria

1. WHEN screen capture permission is missing, the OCR Utility SHALL guide the user to the macOS Screen Recording privacy settings.
2. WHEN keyboard monitoring or accessibility permission is required for Global Shortcut support, the OCR Utility SHALL guide the user to the relevant macOS privacy settings.
3. IF required permissions remain unavailable after user action, the OCR Utility SHALL keep running and present degraded capability status through the Menu Bar Item.
4. WHILE required permissions are unavailable, the OCR Utility SHALL prevent capture attempts that require unavailable permissions and explain the missing permission.

### Requirement 7: Packaging and Startup

**User Story:** AS a macOS user, I want an installable application, so that the OCR Utility can be launched like a normal macOS app.

#### Acceptance Criteria

1. WHEN the project is built for release, the build process SHALL produce a macOS application bundle suitable for local installation.
2. WHEN the user enables launch at login, the OCR Utility SHALL register itself to start after user login.
3. WHEN the user disables launch at login, the OCR Utility SHALL remove its login startup registration.
4. IF launch-at-login registration fails, the OCR Utility SHALL show the registration failure through the Menu Bar Item.

### Requirement 8: App-Only Product Shape

**User Story:** AS a macOS user, I want the OCR Utility to be delivered as a normal macOS app, so that I can use OCR capture without command-line workflows.

#### Acceptance Criteria

1. WHEN the project is built for release, the build process SHALL produce a macOS app bundle as the primary artifact.
2. WHEN the user launches the app bundle, the OCR Utility SHALL provide all supported user-facing OCR capture workflows through the app UI.
3. WHILE the OCR Utility is distributed as a macOS app, the OCR Utility SHALL keep OCR recognition behavior available through app services.
4. IF command-line-only arguments are present in legacy entry points, the OCR Utility SHALL exclude those arguments from the app user interface.
