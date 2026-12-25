const photo = document.querySelector('#drive');
const views = document.querySelectorAll('figcaption a');

for (const view of views) {
  view.addEventListener('click', event => {
    if (event.metaKey || event.ctrlKey || event.shiftKey || event.altKey) return;
    event.preventDefault();
    for (const other of views) other.removeAttribute('aria-current');
    view.setAttribute('aria-current', 'true');
    photo.src = view.href;
    photo.alt = view.dataset.alt;
  });
}
