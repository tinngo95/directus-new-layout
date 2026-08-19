<script setup lang="ts">
import { translateShortcut } from '@directus/composables';
import VButton from '@/components/v-button.vue';
import VIcon from '@/components/v-icon/v-icon.vue';
import VTextOverflow from '@/components/v-text-overflow.vue';
import PrivateViewHeaderBarActions from '@/views/private/private-view/components/private-view-header-bar-actions.vue';

withDefaults(
	defineProps<{
		title?: string;
		icon?: string;
		iconColor?: string;
		hasSidebar?: boolean;
		cancelable?: boolean;
	}>(),
	{
		cancelable: true,
	},
);

defineEmits<{
	cancel: [];
}>();
</script>

<template>
	<header class="header-bar" :class="{ 'has-sidebar': hasSidebar }">
		<div class="cell start">
			<div class="title-outer-prepend">
				<VIcon v-if="icon" class="title-icon" :name="icon" :color="iconColor" />

				<slot v-else name="title-outer:prepend" />
			</div>

			<div class="title-container">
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
		</div>

		<div class="cell end">
			<PrivateViewHeaderBarActions>
				<template #prepend><slot name="actions:prepend" /></template>
				<slot name="actions" />
				<slot name="actions:primary" />
			</PrivateViewHeaderBarActions>

			<VButton
				v-if="cancelable"
				v-tooltip.bottom="`${$t('cancel')} (${translateShortcut(['esc'])})`"
				class="close-button"
				icon
				small
				@click="$emit('cancel')"
			>
				<VIcon name="close" small />
			</VButton>
		</div>
	</header>
</template>

<style lang="scss" scoped>
@use '@/styles/mixins';

.header-bar {
	position: relative;
	display: flex;
	align-items: center;
	gap: var(--header-bar-gap);
	inline-size: 100%;
	block-size: var(--header-bar-height);
	padding-inline: var(--content-padding);
	background-color: var(--theme--background-subdued);

	/* background is set on .v-drawer, border is set on .main */

	&.has-sidebar {
		@include mixins.breakpoint-up('lg') {
			padding-inline-start: 1.125rem;
		}
	}
}

.cell {
	position: relative;
	display: flex;
	align-items: center;
	block-size: var(--header-bar-height);

	&.start {
		flex-grow: 1;
		min-inline-size: 0;
	}

	&.end {
		flex-shrink: 0;
		max-inline-size: calc(100vw - var(--sidebar-collapsed-width) - var(--content-padding) * 2 - var(--header-bar-gap));
	}
}

:is(.title-outer-prepend, .title-outer-append):empty {
	display: contents;
}

.title-outer-prepend {
	display: flex;
	align-items: center;
	align-self: center;
	margin-inline-end: 0.25rem;

	.header-bar:not(.has-sidebar) & {
		@include mixins.breakpoint-up('sm') {
			position: absolute;
			inset-inline-end: 100%;
		}
	}

	.header-bar.has-sidebar & {
		@include mixins.breakpoint-between('sm', 'lg') {
			position: absolute;
			inset-inline-end: 100%;
		}
	}
}

.title-outer-append {
	margin-inline-start: 0.5rem;
}

.close-button {
	--v-button-background-color: transparent;
	--v-button-background-color-hover: var(--theme--background-accent);
	--v-button-color: var(--theme--foreground);

	margin-inline-start: 0.25rem;
	flex-shrink: 0;
}

.cell.end :deep(.button.small:not(.icon)) {
	--v-button-min-width: 5.5rem;

	padding-inline: 0.875rem;
}

.title-icon {
	--v-icon-color: var(--theme--primary);
	flex-shrink: 0;
}

.title-container {
	position: relative;
	display: flex;
	align-items: center;
	align-self: center;
	overflow: hidden;
}

.title {
	display: flex;
	align-items: center;
	position: relative;
	inset-block-start: 0.25rem;

	&:deep(.type-title) {
		--title-block-size: 1.375rem;

		font-family: var(--theme--header--title--font-family);
		font-size: 0.875rem;
		font-weight: 600;
		color: var(--theme--foreground-accent);
		max-inline-size: 100%;
		block-size: var(--title-block-size);
		line-height: var(--title-block-size);
	}
}
</style>
