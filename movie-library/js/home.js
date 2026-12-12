
/* =========================================
   MOVIE LIBRARY — HOME PAGE JAVASCRIPT
   ========================================= */

document.addEventListener('DOMContentLoaded', function () {

    // Keep the date current without requiring a page refresh.
    const dateElement = document.getElementById('current-date');

    if (dateElement) {
        const today = new Date();

        dateElement.textContent = today.toLocaleDateString('en-US', {
            weekday: 'long',
            year: 'numeric',
            month: 'long',
            day: 'numeric'
        });
    }

    // Smoothly scroll to sections linked from the hero buttons.
    const internalLinks = document.querySelectorAll(
        '.hero-actions a[href^="#"]'
    );

    internalLinks.forEach(function (link) {

        link.addEventListener('click', function (event) {

            const targetId = link.getAttribute('href');

            if (!targetId || targetId === '#') {
                return;
            }

            const target = document.querySelector(targetId);

            if (!target) {
                return;
            }

            event.preventDefault();

            const reduceMotion = window.matchMedia(
                '(prefers-reduced-motion: reduce)'
            ).matches;

            target.scrollIntoView({
                behavior: reduceMotion ? 'auto' : 'smooth',
                block: 'start'
            });

        });

    });

});
