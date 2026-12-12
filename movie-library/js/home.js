
/* =====================================
   EgyWorse - HOME JAVASCRIPT
   ===================================== */

document.addEventListener('DOMContentLoaded', function () {

    // Update current date
    const dateElement = document.getElementById('current-date');

    if (dateElement) {
        const today = new Date();

        dateElement.textContent = today.toLocaleDateString(
            'en-US',
            {
                weekday: 'long',
                year: 'numeric',
                month: 'long',
                day: 'numeric'
            }
        );
    }

    // Smooth scrolling for internal links
    const internalLinks = document.querySelectorAll(
        '.hero-actions a[href^="#"]'
    );

    internalLinks.forEach(function (link) {
        link.addEventListener('click', function (event) {

            const targetId = this.getAttribute('href');
            const target = document.querySelector(targetId);

            if (target) {
                event.preventDefault();

                target.scrollIntoView({
                    behavior: 'smooth',
                    block: 'start'
                });
            }
        });
    });

});
