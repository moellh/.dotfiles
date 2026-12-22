const cssUrl = import.meta.url.replace(/renderer\.js$/, 'style.css');
const STYLE_ATTR = 'data-moellh-notebook-style';

function createStyleLink() {
	const link = document.createElement('link');
	link.rel = 'stylesheet';
	link.href = cssUrl;
	link.setAttribute(STYLE_ATTR, 'true');
	return link;
}

export async function activate(ctx) {
	const markdownItRenderer = await ctx.getRenderer('vscode.markdown-it-renderer');
	if (!markdownItRenderer) {
		throw new Error("Could not load 'vscode.markdown-it-renderer'");
	}

	// Register a <template class="markdown-style"> in document.head so every
	// Markdown cell Shadow DOM created by vscode.markdown-it-renderer clones it.
	if (!document.head.querySelector(`template[${STYLE_ATTR}]`)) {
		const template = document.createElement('template');
		template.classList.add('markdown-style');
		template.setAttribute(STYLE_ATTR, 'true');
		template.content.appendChild(createStyleLink());
		document.head.appendChild(template);
	}

	// Also attach to any Markdown cell shadow roots already created before activation.
	for (const el of document.querySelectorAll('*')) {
		if (el.shadowRoot && el.shadowRoot.getElementById('preview')) {
			if (!el.shadowRoot.querySelector(`link[${STYLE_ATTR}]`)) {
				el.shadowRoot.appendChild(createStyleLink());
			}
		}
	}
}
