// Preserve a selectable fallback when a browser denies clipboard access.
export async function copyText(text, feedback, success, link = false) {
  try {
    await navigator.clipboard.writeText(text);
    feedback.textContent = success;
  } catch {
    const field = document.createElement(link ? 'input' : 'textarea');
    field.readOnly = true;
    field.value = text;
    field.setAttribute('aria-label', link ? 'Link zum Kopieren' : 'Anfrage zum Kopieren');
    feedback.replaceChildren(field);
    field.focus();
    field.select();
  }
}
