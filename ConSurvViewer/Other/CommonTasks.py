import glob
import os
import shutil
from PIL import Image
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


def get_files(flutter_package_folder: str, patterns: list[str]) -> list[str]:
    result = []
    for pattern in patterns:
        result.extend(sorted(glob.glob(os.path.join(flutter_package_folder, pattern))))
    return result


def get_size_of_picture(file: str) -> tuple[int, int]:
    with Image.open(file) as picture:
        return picture.size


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
        logo.resize(get_size_of_picture(file), Image.Resampling.LANCZOS).save(file, "PNG")
    for file in get_files(flutter_package_folder, APP_ICON_FILES_WITHOUT_TRANSPARENCY):
        logo_without_transparency.resize(get_size_of_picture(file), Image.Resampling.LANCZOS).save(file, "PNG")
    logo.save(os.path.join(flutter_package_folder, WINDOWS_APP_ICON_FILE), "ICO", sizes=[(size, size) for size in WINDOWS_APP_ICON_SIZES_IN_PIXELS])
    asset_file = os.path.join(flutter_package_folder, LOGO_ASSET_FILE)
    os.makedirs(os.path.dirname(asset_file), exist_ok=True)
    shutil.copyfile(os.path.join(logo_folder, f"{LOGO_NAME}.png"), asset_file)


def common_tasks():
    tf:TFCPS_CodeUnitSpecific_Flutter_Functions=TFCPS_CodeUnitSpecific_Flutter_CLI.parse(__file__)
    tf.do_common_tasks(tf.get_version_of_project(),"con_surv_viewer")#codeunit-version should always be the same as project-version
    codeunit_folder = tf.get_codeunit_folder()
    tf.tfcps_Tools_General.copy_product_resource_to_codeunit_resource_folder(codeunit_folder, "Logo")
    use_logo_as_app_icon(codeunit_folder, os.path.join(codeunit_folder, "con_surv_viewer"))

if __name__ == "__main__":
    common_tasks()
