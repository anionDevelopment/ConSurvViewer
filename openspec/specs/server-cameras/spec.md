# server-cameras Specification

## Purpose

Defines how the app shows the cameras of a ConSurv-server.

## Requirements

### Requirement: The main-menu of a server offers actions

Tapping a server which is available SHALL open the main-menu of the server, which shows the address of the server and
the list of the actions which are available for it. The first action is "List cameras".

#### Scenario: An available server is tapped

- **WHEN** a server which is available is tapped on the home-page
- **THEN** the main-menu of the server shows its address and the action "List cameras"

### Requirement: The cameras are listed with preview and state

The action "List cameras" SHALL open a list which shows the cameras of the server one below the other. Every entry
SHALL show the current preview-image of the camera on the left and the name and the state of the camera on the right.
If the cameras can not be loaded, the list SHALL show the reason and offer to try again.

#### Scenario: The cameras are listed

- **WHEN** the action "List cameras" is tapped
- **THEN** every camera of the server is shown with its preview-image, its name and its state

### Requirement: A camera shows its live stream

Tapping an entry of the camera-list SHALL open a view which plays the live stream of the camera.

#### Scenario: A camera is tapped

- **WHEN** an entry of the camera-list is tapped
- **THEN** the live stream of the camera is played

### Requirement: A camera which supports ONVIF can be moved and zoomed

If a camera reports that it supports PTZ via ONVIF, the view of its live stream SHALL show buttons to move the camera
up, down, left and right and to zoom it in and out. Every button SHALL show a translatable text which names its action
while it is hovered or long-pressed. A camera which does not report this support SHALL show no such buttons. If the
server does not accept a command, the view SHALL show the reason.

#### Scenario: A camera with ONVIF-support is shown

- **WHEN** the live stream of a camera which supports PTZ via ONVIF is shown
- **THEN** the buttons to move and zoom the camera are shown below the stream, and tapping one runs its command on the
  camera

#### Scenario: A camera without ONVIF-support is shown

- **WHEN** the live stream of a camera which does not support PTZ via ONVIF is shown
- **THEN** no buttons to move or zoom the camera are shown

#### Scenario: A command is not accepted

- **WHEN** the server does not accept a command
- **THEN** a message with the reason is shown
