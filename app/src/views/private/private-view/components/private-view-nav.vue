<script setup lang="ts">
import PrivateViewNavFooter from './private-view-nav-footer.vue';
import PrivateViewNavProjectName from './private-view-nav-project-name.vue';

// id attribute for accessibility linking doesn’t work on the top-level element
defineProps<{ id?: string }>();
</script>

<template>
	<aside role="navigation" aria-label="Module Navigation" class="module-nav alt-colors">
		<PrivateViewNavProjectName />

		<div :id class="module-nav-content">
			<slot name="navigation" />
		</div>

		<PrivateViewNavFooter />
	</aside>
</template>

<style scoped>
.module-nav {
	block-size: 100%;
	inline-size: 100%;
	position: relative;
	display: flex;
	flex-direction: column;
	font-size: 0.8125rem;
	background: var(--theme--background-subdued);
}

.module-nav-content {
	--v-list-item-color: var(--theme--navigation--list--foreground);
	--v-list-item-color-hover: var(--theme--navigation--list--foreground-hover);
	--v-list-item-color-active: var(--theme--navigation--list--foreground-active);
	--v-list-item-icon-color: var(--theme--navigation--list--icon--foreground);
	--v-list-item-icon-color-hover: var(--theme--navigation--list--icon--foreground-hover);
	--v-list-item-icon-color-active: var(--theme--navigation--list--icon--foreground-active);
	--v-list-item-background-color: var(--theme--navigation--list--background);
	--v-list-item-background-color-hover: var(--theme--navigation--list--background-hover);
	--v-list-item-background-color-active: var(--theme--navigation--list--background-active);
	--v-divider-color: var(--theme--border-color-accent);
	--v-divider-thickness: 1px;
	--project-header-height: 3.375rem;

	flex: 1;
	min-block-size: 0;
	overflow: hidden auto;

	/* The border is rendered by the main split panel. */
}
</style>
