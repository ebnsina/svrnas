import { features, keys, questions, safety, site, steps } from '#lib/content.ts';

export const prerender = true;

const list = (items: { title: string; text: string }[]) =>
	items.map(({ title, text }) => `- **${title}:** ${text}`).join('\n');

export const GET = () =>
	new Response(
		`# ${site.name}

> ${site.summary}

Install (macOS 14 or later, Xcode and Rex): \`${site.install}\`

## How it works

Where a click logs in depends on the terminal:

${list(steps)}

## Features

${list([keys, safety, ...features])}

## Questions

${list(questions)}

## Links

- [Source code](${site.repository})
- [README](https://raw.githubusercontent.com/ebnsina/svrnas/main/README.md)
- [Changelog](https://raw.githubusercontent.com/ebnsina/svrnas/main/CHANGELOG.md)
`,
		{ headers: { 'content-type': 'text/plain; charset=utf-8' } }
	);
