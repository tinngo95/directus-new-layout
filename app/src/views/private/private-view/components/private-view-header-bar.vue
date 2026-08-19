<script setup lang="ts">
import { computed } from 'vue';
import { useNavBarStore } from '../stores/nav-bar';
import { useSidebarStore } from '../stores/sidebar';
import PrivateViewHeaderBarActionButton from './private-view-header-bar-action-button.vue';
import PrivateViewHeaderBarActions from './private-view-header-bar-actions.vue';
import PrivateViewHeaderBarIcon from './private-view-header-bar-icon.vue';
import VIcon from '@/components/v-icon/v-icon.vue';
import VTextOverflow from '@/components/v-text-overflow.vue';

const props = defineProps<{
	title?: string;
	shadow: boolean;
	inlineNav: boolean;
	icon?: string;
	iconColor?: string;
	showBack?: boolean;
	backTo?: string;
}>();

const navBarStore = useNavBarStore();
const sidebarStore = useSidebarStore();

const showNavToggle = computed(() => {
	if (props.inlineNav) {
		return navBarStore.collapsed;
	}

	return true;
});
</script>

<template>
	<header class="header-bar" :class="{ shadow }">
		<div class="primary">
			<VIcon
				v-if="showNavToggle"
				v-tooltip.bottom="$t('toggle_navigation')"
				small
				class="nav-toggle"
				name="left_panel_open"
				clickable
				@click="navBarStore.expand"
			/>

			<div class="title-outer-prepend">
				<PrivateViewHeaderBarIcon v-if="showBack" v-tooltip.bottom="$t('back')" class="icon" show-back :back-to />

				<PrivateViewHeaderBarIcon v-else-if="icon" class="icon" :icon :icon-color />

				<slot v-else name="title-outer:prepend" />
			</div>

			<div class="title-container">
				<div class="headline">
					<slot name="headline" />
				</div>

				<div class="title">
					<slot name="title">
						<slot name="title:prepend" />

						<h1 class="type-title">
							<VTextOverflow :text="title" placement="bottom">{{ title }}</VTextOverflow>
						</h1>

						<slot name="title:append" />
					</slot>
				</div>
			</div>

			<div class="title-outer-append">
				<slot name="title-outer:append" />
			</div>

			<div class="spacer" />

			<PrivateViewHeaderBarActionButton
				v-tooltip.bottom="$t('toggle_sidebar')"
				class="sidebar-toggle"
				:icon="sidebarStore.collapsed ? 'right_panel_open' : 'right_panel_close'"
				variant="ghost"
				@click="sidebarStore.toggle"
			/>
		</div>

		<PrivateViewHeaderBarActions>
			<template #prepend><slot name="actions:prepend" /></template>
			<slot name="actions" />
			<template #append><slot name="actions:append" /></template>
		</PrivateViewHeaderBarActions>
	</header>
</template>

<style lang="scss" scoped>
@use '@/styles/mixins';

.header-bar {
	--separator-size: 1.5rem;
	--separator-border: 1px solid var(--theme--border-color-accent);

	position: relative;
	z-index: 5;
	background-color: transparent;
	inline-size: 100%;
	padding-inline: var(--content-padding);
	box-shadow: none;
	border-block-end: none;
	block-size: var(--header-bar-height);
	flex-shrink: 0;
	grid-template-rows: repeat(2, 1fr);

	&:not(:has(.nav-toggle))::before {
		content: '';
		position: absolute;
		inset-block-start: 50%;
		inset-inline-start: 0;
		block-size: var(--separator-size);
		border-inline-end: var(--separator-border);
		transform: translateY(-50%);
	}

	&.shadow {
		box-shadow: none;
	}

	@media (width > 22.5rem) {
		display: flex;
		align-items: center;
		gap: 0.6875rem;
	}
}

.primary {
	display: flex;
	align-items: center;
	gap: 0.6875rem;
	padding-block: 0.6875rem;

	@media (width > 22.5rem) {
		display: contents;
	}
}

.icon {
	display: none;

	@include mixins.breakpoint-up('sm') {
		display: flex;
	}
}

.title-outer-prepend:not(:empty) {
	margin-inline-end: -0.25rem;
}

:is(.title-outer-prepend, .title-outer-append):empty {
	display: contents;
}

.title-container {
	position: relative;
	overflow: hidden;
}

.title {
	display: flex;

	&:deep(.type-title) {
		color: var(--theme--foreground);
		font-size: 0.875rem;
		font-weight: 600;
		line-height: 1.5;
		max-inline-size: 100%;

		.render-template img,
		.render-template .preview {
			block-size: 1.2em;
			vertical-align: middle;
		}
	}
}

.headline {
	display: none;
}

.spacer {
	flex-basis: 0;
	flex-grow: 1;
}

.sidebar-toggle {
	order: 1;
}
</style>
