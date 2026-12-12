# version-display Specification

## Purpose

Lets the user see which version of the app is installed.

## Requirements

### Requirement: The hamburger-menu shows the version

The hamburger-menu SHALL show the version of the codeunit unobtrusively at its bottom. The version SHALL be written
into the sourcecode by the build.

#### Scenario: The hamburger-menu is opened

- **WHEN** the hamburger-menu is opened on any page which has it
- **THEN** the version of the codeunit is shown at its bottom
