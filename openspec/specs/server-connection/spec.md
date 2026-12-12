# server-connection Specification

## Purpose

Defines which servers the app trusts and what the user learns when the connection to a server fails.

## Requirements

### Requirement: Certificate-authorities of the device are trusted

Every connection of the app SHALL trust the certificate-authorities of Android, including the ones which the user
installed on the device.

#### Scenario: The user installed an own certificate-authority

- **WHEN** a server has a certificate of a certificate-authority which the user installed and the app is started
- **THEN** the tls-connection to the server is established

### Requirement: The error of a failed check can be read and copied

Pressing the status-icon of a server whose check failed SHALL show the complete error as a text which can be selected
and copied.

#### Scenario: The check failed

- **WHEN** the icon of a warning or of an error is pressed
- **THEN** a dialog shows the complete error, which can be selected and copied
