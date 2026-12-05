package app.capgo.plugin.documentscanner;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertTrue;

import org.junit.Test;

public class ReviewDialogLayoutTest {

    @Test
    public void previewFollowsWindowHeight() {
        // Pixel 9 Pro Fold cover screen in landscape (short window) vs. inner screen.
        int folded = ReviewDialogLayout.previewMaxHeightPx(1080, 1200);
        int unfolded = ReviewDialogLayout.previewMaxHeightPx(2152, 1200);

        assertEquals(486, folded);
        assertEquals(968, unfolded);
        assertTrue("preview must grow again after unfolding", unfolded > folded);
    }

    @Test
    public void capIsHardOnShortWindows() {
        // 300dp window at density 3: the preview must stay within 45% (405px), with no minimum overriding it.
        int windowHeight = 900;
        int preview = ReviewDialogLayout.previewMaxHeightPx(windowHeight, 1200);

        assertEquals(405, preview);
        assertTrue("preview must use less than half of the window", preview < windowHeight / 2);
        assertTrue(ReviewDialogLayout.previewMaxHeightPx(200, 1200) <= 90);
    }

    @Test
    public void unknownWindowHeightUsesFallback() {
        assertEquals(1200, ReviewDialogLayout.previewMaxHeightPx(0, 1200));
        assertEquals(100, ReviewDialogLayout.previewMaxHeightPx(-1, 100));
    }
}
