package app.capgo.plugin.documentscanner;

/**
 * Pure sizing rules for the Android review dialog, kept free of Android types so they can be unit tested.
 */
final class ReviewDialogLayout {

    /** Fraction of the current window height the page preview may use. */
    static final float PREVIEW_MAX_HEIGHT_FRACTION = 0.45f;

    private ReviewDialogLayout() {}

    /**
     * Returns the maximum preview height for the given window height. The 45% limit is a hard cap, so the
     * dialog title, message and buttons stay on screen on short windows (foldable cover screens, landscape,
     * split screen), and the preview grows again when the window grows (unfolding).
     *
     * @param windowHeightPx current window height in pixels; values {@code <= 0} mean "unknown"
     * @param fallbackHeightPx height to use while the window height is unknown
     */
    static int previewMaxHeightPx(int windowHeightPx, int fallbackHeightPx) {
        if (windowHeightPx <= 0) {
            return Math.max(0, fallbackHeightPx);
        }
        return Math.max(1, Math.round(windowHeightPx * PREVIEW_MAX_HEIGHT_FRACTION));
    }
}
