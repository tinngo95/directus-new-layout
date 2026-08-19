<script lang="ts" setup>
import { AccordionRoot } from 'reka-ui';
import { useSidebarStore } from '../stores/sidebar';
import AiSidebarDetail from '@/ai/components/ai-sidebar-detail.vue';
import { useServerStore } from '@/stores/server';

const serverStore = useServerStore();
const sidebarStore = useSidebarStore();
</script>

<template>
	<aside role="contentinfo" class="sidebar alt-colors" aria-label="Module Sidebar">
		<AccordionRoot
			v-model="sidebarStore.activeAccordionItem"
			type="single"
			collapsible
			class="accordion-root"
			:class="{ 'ai-disabled': !serverStore.info.ai_enabled }"
		>
			<slot name="sidebar" />
		</AccordionRoot>
		<AiSidebarDetail v-if="serverStore.info.ai_enabled" class="ai-sidebar-detail" />
	</aside>
</template>

<style scoped>
.sidebar {
	--theme--sidebar--background: var(--theme--background);
	--theme--sidebar--section--toggle--background: var(--theme--background);
	--theme--sidebar--section--toggle--border-color: var(--theme--border-color-subdued);
	--theme--sidebar--section--toggle--foreground: var(--theme--foreground-accent);

	inline-size: 100%;
	block-size: 100%;
	position: relative;
	overflow: hidden;
	background-color: var(--theme--background);
	border-inline-start: 1px solid var(--theme--border-color-accent);
	font-family: var(--theme--sidebar--font-family);
}

.accordion-root {
	/* 3.375rem leaves space for the the AI toggle at the bottom */
	block-size: calc(100% - 3.375rem);
	display: flex;
	flex-direction: column;
}

.accordion-root.ai-disabled {
	block-size: 100%;
}

.ai-sidebar-detail {
	position: absolute;
	inset-block-end: 0;
	z-index: 2;
}
</style>
