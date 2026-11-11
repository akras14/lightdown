// Code blocks: a copy button in the top-right corner, shown on hover. The app puts the text on the
// pasteboard (PreviewWebView.copyCode) and answers with ldCodeCopied. Uses ldPost from
// preview.html and LD_VIEWER_ICONS from viewer.js.
let ldCodeCopyButton = null, ldCodeCopyTimer = 0;

// Puts each code block in a wrapper with the button, so it stays in the corner when the code
// scrolls sideways. Diagrams (drawn later from their block) and front matter values are left
// alone. Called by ldRender after highlighting.
function ldCodeAddCopyButtons(container) {
  container.querySelectorAll('pre').forEach(pre => {
    if (pre.querySelector(':scope > code.language-mermaid') || pre.closest('.frontmatter')) return;
    const wrapper = document.createElement('div');
    wrapper.className = 'ld-code';
    const button = document.createElement('button');
    button.className = 'ld-code-copy';
    button.title = 'Copy';
    button.setAttribute('aria-label', 'Copy');
    button.tabIndex = -1;
    button.innerHTML = LD_VIEWER_ICONS.copy;
    pre.replaceWith(wrapper);
    wrapper.append(pre, button);
  });
}

function ldCodeCopied(copied) {
  const button = ldCodeCopyButton;
  if (!button) return;
  const state = copied ? 'copied' : 'failed';
  button.dataset.state = state;
  button.innerHTML = LD_VIEWER_ICONS[state];
  clearTimeout(ldCodeCopyTimer);
  ldCodeCopyTimer = setTimeout(() => { delete button.dataset.state; button.innerHTML = LD_VIEWER_ICONS.copy; }, 1500);
}

document.addEventListener('click', e => {
  const button = e.target.closest('#content .ld-code-copy');
  if (!button) return;
  e.preventDefault();
  if (ldCodeCopyButton && ldCodeCopyButton !== button) {
    delete ldCodeCopyButton.dataset.state;
    ldCodeCopyButton.innerHTML = LD_VIEWER_ICONS.copy;
  }
  ldCodeCopyButton = button;
  ldPost({ type: 'copyCode', text: button.parentElement.querySelector('pre').textContent });
});
