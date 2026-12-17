import glob
import io
import os
import shutil
from PIL import Image
from ScriptCollection.GeneralUtilities import GeneralUtilities
from ScriptCollection.TFCPS.Flutter.TFCPS_CodeUnitSpecific_Flutter import TFCPS_CodeUnitSpecific_Flutter_Functions,TFCPS_CodeUnitSpecific_Flutter_CLI

LOGO_NAME = "ConSurvViewerLogo"
# The icon-files of the platforms, relative to the folder of the flutter-package. Every one of them is replaced by the
# logo in the size the file already has, so the sizes the platforms expect are defined by these files themselves.
APP_ICON_FILES_WITH_TRANSPARENCY = [
    "android/app/src/main/res/mipmap-*/ic_launcher.png",
    "macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_*.png",
    "web/favicon.png",
    "web/icons/Icon-[0-9]*.png",
]
# ios does not accept an app-icon with transparency, and a maskable icon has to fill its whole area.
APP_ICON_FILES_WITHOUT_TRANSPARENCY = [
    "ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-*.png",
    "web/icons/Icon-maskable-*.png",
]
WINDOWS_APP_ICON_FILE = "windows/runner/resources/app_icon.ico"
WINDOWS_APP_ICON_SIZES_IN_PIXELS = [16, 32, 48, 256]
# The color of the tile of the logo (see Other/Scripts/PrepareBuildCodeunits.py), which fills the corners where no transparency is possible.
LOGO_TILE_COLOR = "#415F91"
# The file the app itself shows, see the "assets"-section of pubspec.yaml.
LOGO_ASSET_FILE = "assets/ConSurvViewerLogo.png"
# The file which states the version of the codeunit to the app, which shows it in its menu.
VERSION_FILE = "lib/codeunit_version.dart"
# The file which states the commit the app is built from. It is not committed (see the .gitignore of the flutter-package),
# because it would change with every commit.
COMMIT_ID_FILE = "lib/codeunit_commit_id.dart"
COMMIT_ID_LENGTH = 6


def get_files(flutter_package_folder: str, patterns: list[str]) -> list[str]:
    result = []
    for pattern in patterns:
        result.extend(sorted(glob.glob(os.path.join(flutter_package_folder, pattern))))
    return result


def get_size_of_picture(file: str) -> tuple[int, int]:
    with Image.open(file) as picture:
        return picture.size


def get_pixels_of_all_frames(picture_file: str | io.BytesIO) -> list[tuple[tuple[int, int], bytes]]:
    """Returns size and pixels of every frame of the picture-file; an ico-file contains one frame per size."""
    result: list[tuple[tuple[int, int], bytes]] = []
    with Image.open(picture_file) as picture:
        sizes = sorted(picture.info["sizes"]) if picture.format == "ICO" else [picture.size]
        for size in sizes:
            if picture.format == "ICO":
                picture.size = size
            result.append((size, picture.convert("RGBA").tobytes()))
    return result


def save_if_pixels_changed(picture: Image.Image, file: str, file_format: str, **save_arguments) -> None:
    """The encoded bytes of a picture-file depend on the version of the encoder, so the file is only written if its pixels
    change: otherwise every build would change the icon-files although they show exactly the same picture, which would
    break the idempotency of the pipeline."""
    encoded_picture = io.BytesIO()
    picture.save(encoded_picture, file_format, **save_arguments)
    encoded_picture.seek(0)
    if get_pixels_of_all_frames(encoded_picture) != get_pixels_of_all_frames(file):
        with open(file, "wb") as target_file:
            target_file.write(encoded_picture.getvalue())


def use_logo_as_app_icon(codeunit_folder: str, flutter_package_folder: str) -> None:
    """Replaces the app-icons of all platforms and the logo the app shows itself by the logo of the product, which was
    imported as a resource of the codeunit before."""
    logo_folder = os.path.join(codeunit_folder, "Other", "Resources", "Logo")
    with Image.open(os.path.join(logo_folder, f"{LOGO_NAME}.png")) as opened_logo:
        logo = opened_logo.convert("RGBA")
    logo_without_transparency = Image.new("RGBA", logo.size, LOGO_TILE_COLOR)
    logo_without_transparency.alpha_composite(logo)
    logo_without_transparency = logo_without_transparency.convert("RGB")
    for file in get_files(flutter_package_folder, APP_ICON_FILES_WITH_TRANSPARENCY):
        save_if_pixels_changed(logo.resize(get_size_of_picture(file), Image.Resampling.LANCZOS), file, "PNG")
    for file in get_files(flutter_package_folder, APP_ICON_FILES_WITHOUT_TRANSPARENCY):
        save_if_pixels_changed(logo_without_transparency.resize(get_size_of_picture(file), Image.Resampling.LANCZOS), file, "PNG")
    save_if_pixels_changed(logo, os.path.join(flutter_package_folder, WINDOWS_APP_ICON_FILE), "ICO", sizes=[(size, size) for size in WINDOWS_APP_ICON_SIZES_IN_PIXELS])
    asset_file = os.path.join(flutter_package_folder, LOGO_ASSET_FILE)
    os.makedirs(os.path.dirname(asset_file), exist_ok=True)
    shutil.copyfile(os.path.join(logo_folder, f"{LOGO_NAME}.png"), asset_file)


def write_version_file(flutter_package_folder: str, version: str) -> None:
    content = "\n".join([
        '// This file is generated by "Other/CommonTasks.py" of the codeunit. Do not modify.',
        "",
        "/// The version of the codeunit the app is built from.",
        f"const String codeunitVersion = '{version}';",
        "",
    ])
    with open(os.path.join(flutter_package_folder, VERSION_FILE), "w", encoding="utf-8", newline="\n") as file:
        file.write(content)


def write_commit_id_file(codeunit_folder: str, flutter_package_folder: str) -> None:
    commit_id_resource = os.path.join(codeunit_folder, "Other", "Resources", "Constants", "CommitId.value.txt")
    with open(commit_id_resource, encoding="utf-8") as file:
        commit_id = file.read().strip()[:COMMIT_ID_LENGTH]
    content = "\n".join([
        '// This file is generated by "Other/CommonTasks.py" of the codeunit. Do not modify.',
        "",
        "/// The first characters of the id of the commit the app is built from.",
        f"const String codeunitCommitId = '{commit_id}';",
        "",
    ])
    with open(os.path.join(flutter_package_folder, COMMIT_ID_FILE), "w", encoding="utf-8", newline="\n") as file:
        file.write(content)


def common_tasks():
    tf:TFCPS_CodeUnitSpecific_Flutter_Functions=TFCPS_CodeUnitSpecific_Flutter_CLI.parse(__file__)
    version = tf.get_version_of_project()
    tf.do_common_tasks(version,"con_surv_viewer")#codeunit-version should always be the same as project-version
    codeunit_folder = tf.get_codeunit_folder()
    write_version_file(os.path.join(codeunit_folder, "con_surv_viewer"), version)
    write_commit_id_file(codeunit_folder, os.path.join(codeunit_folder, "con_surv_viewer"))
    tf.tfcps_Tools_General.copy_product_resource_to_codeunit_resource_folder(codeunit_folder, "Logo")
    use_logo_as_app_icon(codeunit_folder, os.path.join(codeunit_folder, "con_surv_viewer"))
    tf.organize_translations("con_surv_viewer/lib/l10n",GeneralUtilities.get_common_supported_ui_languages_for_flutter(True))
if __name__ == "__main__":
    common_tasks()
