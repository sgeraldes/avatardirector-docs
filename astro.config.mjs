// @ts-check
import { defineConfig } from 'astro/config';
import starlight from '@astrojs/starlight';
import sitemap from '@astrojs/sitemap';
import tailwindcss from '@tailwindcss/vite';

const SITE = 'https://sgeraldes.github.io';
const BASE = '/avatardirector-docs';

export default defineConfig({
	site: SITE,
	base: BASE,
	trailingSlash: 'never',
	integrations: [
		starlight({
			title: 'AvatarDirector',
			description:
				'Real-time avatar control for Unreal Engine 5.7. Drives a MetaHuman from any backend over a single TCP socket.',
			favicon: '/favicon.png',
			components: {
				SiteTitle: './src/components/starlight/SiteTitle.astro',
			},
			customCss: ['./src/styles/global.css'],
			social: [
				{
					icon: 'github',
					label: 'GitHub',
					href: 'https://github.com/sgeraldes/avatardirector-docs',
				},
			],
			defaultLocale: 'root',
			locales: {
				root: { label: 'English', lang: 'en' },
				es: { label: 'Español', lang: 'es' },
			},
			pagefind: true,
			sidebar: [
				{
					label: 'Getting started',
					translations: { es: 'Comenzar' },
					items: [
						{ label: 'Overview', translations: { es: 'Visión general' }, slug: 'overview' },
						{ label: 'Prerequisites', translations: { es: 'Requisitos' }, slug: 'prerequisites' },
						{ label: 'Installation', translations: { es: 'Instalación' }, slug: 'installation' },
					],
				},
				{
					label: 'TCP protocol & backend',
					translations: { es: 'Protocolo TCP y backend' },
					items: [
						{ label: 'TCP protocol', translations: { es: 'Protocolo TCP' }, slug: 'protocol/tcp' },
						{ label: 'Command reference', translations: { es: 'Referencia de comandos' }, slug: 'protocol/commands' },
						{ label: 'Lip-sync settings', translations: { es: 'Ajustes de lip-sync' }, slug: 'protocol/lipsync-settings' },
						{ label: 'Runtime config', translations: { es: 'Config en runtime' }, slug: 'protocol/runtime-config' },
						{ label: 'Session lifecycle', translations: { es: 'Ciclo de vida de la sesión' }, slug: 'protocol/session-lifecycle' },
					],
				},
				{
					label: 'Liveness & tuning',
					translations: { es: 'Liveness y tuning' },
					items: [
						{ label: 'Humane Motion', translations: { es: 'Movimiento humano' }, slug: 'features/humane-motion' },
						{ label: 'Idle behaviors', translations: { es: 'Comportamientos idle' }, slug: 'features/idle-behaviors' },
						{ label: 'Body idle', translations: { es: 'Idle de cuerpo' }, slug: 'features/body-idle' },
					],
				},
				{
					label: 'Reference',
					translations: { es: 'Referencia' },
					items: [
						{ label: 'Support', translations: { es: 'Soporte' }, slug: 'reference/support' },
						{ label: 'Compliance audit', translations: { es: 'Auditoría de compliance' }, slug: 'reference/compliance-audit' },
					],
				},
				{
					label: 'Release notes',
					translations: { es: 'Notas de versión' },
					items: [
						{ label: 'LS015 — Liveness & Tuning Update', translations: { es: 'LS015 — Actualización de liveness y tuning' }, slug: 'releases/ls015' },
						{ label: 'LS009 — Session persistence & mouth gate', translations: { es: 'LS009 — Persistencia de sesión y mouth gate' }, slug: 'releases/ls009' },
					],
				},
			],
		}),
		sitemap(),
	],
	vite: {
		plugins: [tailwindcss()],
	},
});
