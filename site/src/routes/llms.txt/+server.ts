import { facts, questions, site } from '#lib/content.ts';

export const prerender = true;

const list = (items: { title: string; text: string }[]) =>
	items.map(({ title, text }) => `- **${title}:** ${text}`).join('\n');

export const GET = () =>
	new Response(
		`# ${site.name}

> ${site.summary}

Download (macOS 14 or later, needs Rex): ${site.download}

Unzip it, drag Svrnas to Applications and open it. macOS blocks it the first time: click Done, then Open Anyway in System Settings, under Privacy & Security.

Or build it, with Xcode: \`${site.install}\`

## What it does

${list(facts.map(({ title, lead, text }) => ({ title, text: `${lead} ${text}` })))}

## Questions

${list(questions)}

## Links

- [Source code](${site.repository})
- [README](https://raw.githubusercontent.com/ebnsina/svrnas/main/README.md)
- [Changelog](https://raw.githubusercontent.com/ebnsina/svrnas/main/CHANGELOG.md)
`,
		{ headers: { 'content-type': 'text/plain; charset=utf-8' } }
	);
