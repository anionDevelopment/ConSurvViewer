# ConSurvViewer

## Features

This section lists the features which one can expect from an android-app for an ip-camera-management-system. The `state` was determined directly in the source-code: `available` means the feature is implemented and usable, `unavailable` means it is not (yet) usable (planned, prepared or only partially present).
The ids `feat-1` to `feat-26` were used by ConSurv, from which this product was separated, and are therefore not used again.

| Id      | State       | Description                                                                                                                                                         |
| ------- | ----------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| feat-27 | available   | Selectable color-scheme (follow the system, light or dark), stored on the device.                                                                                   |
| feat-28 | unavailable | Viewing the cameras of a ConSurv-instance (the app currently only contains a settings-page); see [issue 8](https://github.com/anionDevelopment/ConSurv/issues/8). |

## Findings

This section collects the findings of all code-reviews, security-checks, bug-searches and performance-analyses which are documented in the markdown-files of this repository.
Every finding has an id with a prefix (`SEC` for a security-weakness, `BUS` for wrong business-logic, `PER` for a performance-issue, `BUG` for any other bug and `OTH` for everything else) followed by an ascending number written without leading zeros.
The findings of ConSurv, from which this product was separated, concern only the parts of ConSurv which are not part of this repository and are therefore not listed here.
A fixed finding stays in this table and its id is struck through.

| Id  | Priority | State | Description | Impact | Notes |
| --- | -------- | ----- | ----------- | ------ | ----- |
