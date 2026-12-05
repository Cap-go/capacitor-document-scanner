package app.capgo.plugin.documentscanner;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertTrue;

import org.junit.Test;

public class ReviewDialogLayoutTest {

    @Test
    public void previewFollowsWindowHeight() {
        // Pixel 9 Pro Fold cover screen in landscape (short window) vs. inner screen.
        int folded = ReviewDialogLayout.previewMaxHeightPx(1080, 200, 1200);
        int unfolded = ReviewDialogLayout.previewMaxHeightPx(2152, 200, 1200);

        assertEquals(486, folded);
        assertEquals(968, unfolded);
        assertTrue("preview must grow again after unfolding", unfolded > folded);
    }

    @Test
    public void previewLeavesRoomForDialogChrome() {
        int windowHeight = 900;
        int preview = ReviewDialogLayout.previewMaxHeightPx(windowHeight, 200, 1200);

        assertTrue("preview must use less than half of the window", preview < windowHeight / 2);
    }

    @Test
    public void previewNeverGoesBelowMinimum() {
        assertEquals(200, ReviewDialogLayout.previewMaxHeightPx(300, 200, 1200));
    }

    @Test
    public void unknownWindowHeightUsesFallback() {
        assertEquals(1200, ReviewDialogLayout.previewMaxHeightPx(0, 200, 1200));
        assertEquals(200, ReviewDialogLayout.previewMaxHeightPx(-1, 200, 100));
    }
}
