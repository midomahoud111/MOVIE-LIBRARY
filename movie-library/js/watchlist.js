document.addEventListener('DOMContentLoaded', function () {

    const removeForms = document.querySelectorAll(
        '.remove-form, .watchlist-table form'
    );

    removeForms.forEach(function (form) {

        form.addEventListener('submit', function (event) {

            const confirmed = window.confirm(
                'Remove this movie from your watchlist?'
            );

            if (!confirmed) {
                event.preventDefault();
            }

        });

    });

    // Make the summary table usable on narrow screens.
    const table = document.querySelector('.watchlist-table');

    if (
        table &&
        !table.parentElement.classList.contains('watchlist-table-wrap')
    ) {
        const wrapper = document.createElement('div');

        wrapper.className = 'watchlist-table-wrap';

        table.parentNode.insertBefore(wrapper, table);

        wrapper.appendChild(table);
    }

});
