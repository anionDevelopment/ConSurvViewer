# version-display Specification

## Purpose

Lets the user see which version of the app is installed.

## Requirements

### Requirement: The hamburger-menu shows the version

The hamburger-menu SHALL show the version of the codeunit unobtrusively at its bottom, in the format `v1.2.3 (abcdef)`
(the version, followed by the first 6 characters of the id of the commit in brackets). The version and the commit-id
SHALL be written into the sourcecode by the build. The system-bars of Android SHALL NOT cover the version.

#### Scenario: The hamburger-menu is opened

- **WHEN** the hamburger-menu is opened on any page which has it
- **THEN** the version of the codeunit and the start of the commit-id are shown at its bottom, above the navigation-bar
