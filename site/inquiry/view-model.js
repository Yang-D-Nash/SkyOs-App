import { estimateFor, projectMessage, prompts } from './model.js';

// Keep explicit service choices when switching film references.
// Labels and package data come from the same catalog as the rendered form.
export function createInquiry(services, projects, initialKind, initialProject) {
  let kind = initialKind;
  let explicit = false;
  let project = initialProject;
  let frame = '';

  function chooseKind(value) {
    if (!services.has(value)) return;
    kind = value;
    explicit = true;
  }

  function chooseProject(slug) {
    if (slug && !projects.has(slug)) return;
    project = slug;
    frame = '';
    if (slug && !explicit) kind = projects.get(slug).kind;
  }

  function message(note, rights) {
    return projectMessage({
      kind: services.get(kind).label,
      reference: projects.get(project)?.label,
      frame, rights, note
    });
  }

  return {
    chooseKind, chooseProject, message,
    setFrame(value) { frame = value; },
    get kind() { return kind; },
    get project() { return project; },
    get prompt() { return prompts[kind]; },
    get estimate() { return estimateFor(kind, services.get(kind)); }
  };
}
