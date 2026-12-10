"""The logo of ConSurvViewer (a camera seen from the front: a housing with a viewfinder on top, a lens in its center and a
recording-light in its upper-right corner) and drawing-helpers shared by the picture-generating scripts in this folder.

The logo is defined once here, so every picture which shows the logo shows the same logo.
Its coordinates are given in the coordinate-system of an adaptive-icon-layer of android, which is 108x108 dp. Only the
circle with a diameter of 66 dp in its center is guaranteed to be visible there (the "safe zone"), so the logo stays
inside it.

It is not called "Generate*.py", so `GenerateAllPictures.py` correctly does not try to run it as a picture-script.

Requires Pillow (`pip install Pillow`).
"""

from PIL import Image, ImageDraw

LAYER_SIZE_IN_DP = 108
# The part of an adaptive-icon-layer which a launcher shows at most (the outer 18 dp on each side are only used for
# effects like parallax).
VISIBLE_AREA_START_IN_DP = 18
VISIBLE_AREA_SIZE_IN_DP = 72

# The seed-color of the theme of the app (see "con_surv_viewer/lib/app_theme.dart"), so the logo matches the app.
LOGO_COLOR = (13, 71, 161, 255)
# The color of the recording-light.
RECORDING_LIGHT_COLOR = (229, 57, 53, 255)

_HOUSING_IN_DP = (26, 38, 82, 74)
_HOUSING_CORNER_RADIUS_IN_DP = 8
_VIEWFINDER_IN_DP = (34, 32, 48, 40)
_VIEWFINDER_CORNER_RADIUS_IN_DP = 2
_LENS_CENTER_IN_DP = (54, 56)
_LENS_OUTER_RADIUS_IN_DP = 13
_LENS_RING_RADIUS_IN_DP = 10
_LENS_INNER_RADIUS_IN_DP = 6
_RECORDING_LIGHT_CENTER_IN_DP = (74, 45)
_RECORDING_LIGHT_RADIUS_IN_DP = 3

_SUPERSAMPLING_FACTOR = 4


def draw_logo(image: Image.Image, origin: tuple, pixels_per_dp: float, color: tuple, background_color: tuple) -> None:
    """Draws the logo into `image`. `origin` is the pixel-position of the point (0 dp, 0 dp) of the coordinate-system
    of the logo, `pixels_per_dp` its scale. `background_color` is the color the lens is cut out of the housing with."""
    draw = ImageDraw.Draw(image)

    def to_pixels(x_in_dp: float, y_in_dp: float) -> tuple:
        return (origin[0] + x_in_dp * pixels_per_dp, origin[1] + y_in_dp * pixels_per_dp)

    def draw_circle(center_in_dp: tuple, radius_in_dp: float, fill: tuple) -> None:
        center = to_pixels(center_in_dp[0], center_in_dp[1])
        radius = radius_in_dp * pixels_per_dp
        draw.ellipse([center[0] - radius, center[1] - radius, center[0] + radius, center[1] + radius], fill=fill)

    draw.rounded_rectangle(
        [to_pixels(_VIEWFINDER_IN_DP[0], _VIEWFINDER_IN_DP[1]), to_pixels(_VIEWFINDER_IN_DP[2], _VIEWFINDER_IN_DP[3])],
        radius=_VIEWFINDER_CORNER_RADIUS_IN_DP * pixels_per_dp,
        fill=color,
    )
    draw.rounded_rectangle(
        [to_pixels(_HOUSING_IN_DP[0], _HOUSING_IN_DP[1]), to_pixels(_HOUSING_IN_DP[2], _HOUSING_IN_DP[3])],
        radius=_HOUSING_CORNER_RADIUS_IN_DP * pixels_per_dp,
        fill=color,
    )
    draw_circle(_LENS_CENTER_IN_DP, _LENS_OUTER_RADIUS_IN_DP, background_color)
    draw_circle(_LENS_CENTER_IN_DP, _LENS_RING_RADIUS_IN_DP, color)
    draw_circle(_LENS_CENTER_IN_DP, _LENS_INNER_RADIUS_IN_DP, background_color)
    draw_circle(_RECORDING_LIGHT_CENTER_IN_DP, _RECORDING_LIGHT_RADIUS_IN_DP, RECORDING_LIGHT_COLOR)


def render_supersampled(size: tuple, painter) -> Image.Image:
    """Lets `painter(image, scale)` paint on an RGBA-image which is `_SUPERSAMPLING_FACTOR` times larger than `size`
    (`scale` is that factor, every pixel-value of the painter has to be multiplied with it) and scales the result down
    to `size`, which gives smooth edges."""
    image = Image.new("RGBA", (size[0] * _SUPERSAMPLING_FACTOR, size[1] * _SUPERSAMPLING_FACTOR), (0, 0, 0, 0))
    painter(image, _SUPERSAMPLING_FACTOR)
    return image.resize(size, Image.Resampling.LANCZOS)


def lerp_color(first: tuple, second: tuple, ratio: float) -> tuple:
    """The color between `first` and `second`, `ratio` of the way from the first to the second."""
    return tuple(round(first[channel] + (second[channel] - first[channel]) * ratio) for channel in range(3))
