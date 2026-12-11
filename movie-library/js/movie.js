/* ==========================================================================
   EgyWorse Movie Detail Script (js/movie.js)
   Adds:
   1. Smooth fade-in animation for the movie detail card and actions section.
   2. Subtle button feedback on Watchlist & Rating form submit without blocking
      the normal PHP POST request to watchlist_toggle.php or rate.php.
   ========================================================================== */

document.addEventListener('DOMContentLoaded', function () {
    const detailSection = document.querySelector('.movie-detail');
    const actionsSection = document.querySelector('.movie-actions');
    const watchlistForm = document.querySelector('.watchlist-form');
    const rateForm = document.querySelector('.rate-form');

    // 1. Trigger smooth entrance animations right after page load
    requestAnimationFrame(function () {
        if (detailSection) {
            detailSection.classList.add('is-visible');
        }
        if (actionsSection) {
            actionsSection.classList.add('is-visible');
        }
    });

    // Helper: add a quick click pulse and update button text while submitting
    function attachSubmitFeedback(form, buttonId, submittingText) {
        if (!form) return;

        form.addEventListener('submit', function () {
            const btn = document.getElementById(buttonId);
            if (!btn) return;

            btn.classList.add('btn-pulse');
            if (submittingText) {
                btn.textContent = submittingText;
            }
        });
    }

    attachSubmitFeedback(watchlistForm, 'watchlist-btn', 'Updating...');
    attachSubmitFeedback(rateForm, 'rate-btn', 'Saving...');
});