/* ==========================================================================
   EgyWorse Movie Catalog Script (js/movies.js)
   Adds:
   1. Staggered fade + slide-up animation when cards load.
   2. Instant client-side filtering as you type/change genre (while STILL letting
      the form submit to movies.php for real database sorting & full searches).
   ========================================================================== */

document.addEventListener('DOMContentLoaded', function () {
    const cards = Array.from(document.querySelectorAll('#movies-grid .movie-card'));
    const searchInput = document.getElementById('movie-search');
    const genreSelect = document.getElementById('genre-filter');
    const sortSelect = document.getElementById('sort-filter');
    const grid = document.getElementById('movies-grid');
    const heading = document.querySelector('.catalog-header h1');

    // 1. Staggered entrance animation for movie cards
    cards.forEach(function (card, index) {
        // Cap the delay at 600ms so huge lists don't take forever to appear
        const delay = Math.min(index * 45, 600);
        setTimeout(function () {
            card.classList.add('is-visible');
        }, delay);
    });

    // Helper: read searchable text (title + meta) from a card
    function getCardText(card) {
        const title = (card.querySelector('.movie-title')?.textContent || '').toLowerCase();
        const meta = (card.querySelector('.movie-meta')?.textContent || '').toLowerCase();
        return { title, meta };
    }

    // 2. Live visual filter (updates visible cards immediately without blocking PHP submit)
    function applyLiveFilter() {
        if (!cards.length) return;

        const query = (searchInput?.value || '').trim().toLowerCase();
        const selectedGenre = (genreSelect?.value || '').trim().toLowerCase();
        let visibleCount = 0;

        cards.forEach(function (card) {
            const { title, meta } = getCardText(card);
            const matchesQuery = query === '' || title.includes(query) || meta.includes(query);
            // card() renders "Year · Genre" inside .movie-meta, so we check meta for genre
            const matchesGenre = selectedGenre === '' || meta.includes(selectedGenre);

            if (matchesQuery && matchesGenre) {
                card.classList.remove('is-filtered-out');
                visibleCount++;
            } else {
                card.classList.add('is-filtered-out');
            }
        });

        // Update the heading count to reflect visible cards
        if (heading) {
            heading.textContent = 'All Movies (' + visibleCount + ')';
        }

        // Show or remove a temporary live "no matches" note if needed
        let liveEmpty = grid?.querySelector('.live-empty-note');
        if (visibleCount === 0 && !grid?.querySelector('.empty-message')) {
            if (!liveEmpty && grid) {
                liveEmpty = document.createElement('p');
                liveEmpty.className = 'empty-message live-empty-note';
                liveEmpty.textContent = 'No matching movies on this view. Press Apply to search all records.';
                grid.appendChild(liveEmpty);
            }
        } else if (liveEmpty) {
            liveEmpty.remove();
        }
    }

    // Listen to typing in search box and changing genre dropdown
    if (searchInput) {
        searchInput.addEventListener('input', applyLiveFilter);
    }

    if (genreSelect) {
        genreSelect.addEventListener('change', applyLiveFilter);
    }

    // When sort changes, submit the GET form so MySQL sorts the full dataset properly
    if (sortSelect && sortSelect.form) {
        sortSelect.addEventListener('change', function () {
            sortSelect.form.submit();
        });
    }
});