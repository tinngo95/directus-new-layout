# Directus 11 to 12 UI Backport Guide

## 1. Bối cảnh

Tài liệu này ghi lại việc backport có chọn lọc giao diện Directus 12 về fork Directus 11.17.4, nhằm giúp áp dụng cùng
thay đổi cho một project Directus 11 khác mà không cần nâng toàn bộ Directus lên version 12.

- Source đích hiện tại: Directus fork 11.17.4
- UI tham chiếu: Directus 12.2.0
- Phạm vi hiện tại: `VDrawer`, màn hình **Creating New Collection** và trạng thái selected của icon trên module
  navigation rail
- Không thay đổi API, database schema hoặc nghiệp vụ tạo collection
- Theme light/dark tiếp tục sử dụng các CSS variable của Directus

> Đây là backport UI theo từng phần, không phải copy nguyên source Directus 12. Một số API và component của Directus 12
> không tồn tại trong 11.17.4 nên đã được điều chỉnh để tương thích.

## 2. Các file được cập nhật

### Component dùng chung

1. `app/src/components/v-drawer.vue`
2. `app/src/components/v-drawer-header.vue`

Thay đổi trong hai file này ảnh hưởng tới tất cả màn hình đang dùng `VDrawer`. Cần kiểm tra regression các drawer khác
sau khi áp dụng.

### Màn hình Creating New Collection

3. `app/src/modules/settings/routes/data-model/new-collection.vue`

File này chứa nội dung form, tab sidebar và các nút `Next` / `Finish Setup` của drawer tạo collection.

### Module navigation rail

4. `app/src/views/private/components/module-bar.vue`
5. `app/src/views/private/components/module-bar-button.vue` (file mới)

Hai file này điều khiển kích thước, khoảng cách, hit area và trạng thái selected của icon trên thanh module navigation
bên trái.

## 3. Kết quả giao diện Drawer mong muốn

Drawer sau khi cập nhật có cấu trúc:

```text
VDrawer
├── Header: nền subdued, không có border
│   ├── Icon + title ở đầu, căn giữa theo chiều dọc
│   └── Primary action + close ở cuối
└── Content
    ├── Sidebar: nền subdued
    └── Main/form: nền trắng
        ├── border-top
        ├── border-left khi có sidebar trên desktop
        └── bo góc trên-trái
```

Lưu ý màu border shell: giữ độ dày `1px` nhưng dùng `--theme--border-color-accent`. Token `subdued` của fork quá nhạt ở
độ dày này.

### Border shell mảnh và sắc như version mới

Không thay đổi global `--theme--border-width` vì sẽ tác động tới form/input. Chỉ cố định các đường phân tách của
application shell ở `1px` và dùng `--theme--border-color-subdued`: main panel, cạnh right sidebar, header separator và
divider trong navigation.

Để gap toolbar thực sự đều, cả `prepend`, slot mặc định và `append` phải nằm trong cùng `.actions`; nếu để Search ngoài
wrapper, nó sẽ nhận gap của header thay vì `gap: 0.25rem` của toolbar.

Right sidebar tự render border ở cả trạng thái collapsed và expanded:

```scss
.sidebar {
	border-inline-start: var(--theme--border-width) solid var(--theme--border-color-subdued);
}
```

Các yêu cầu đã chốt:

- Không căn giữa icon và title theo chiều ngang; cả cụm nằm ở đầu header.
- Icon và title chỉ được căn giữa quang học theo chiều dọc.
- Header không có border.
- Border chỉ bao phần main/form màu trắng: cạnh trên và cạnh trái.
- Sidebar và header dùng nền `background-subdued`.
- Form có khoảng trống rộng hơn phiên bản Directus 11 mặc định.
- Nút hành động là nút chữ `Next` / `Finish Setup`, thay cho icon-only button.

## 4. Thay đổi chính trong `v-drawer.vue`

### 4.1 Header nằm ngoài content

`VDrawerHeader` được đưa lên thành phần tử trực tiếp của `.v-drawer`, đứng trước mobile sidebar và `.content`. Header
nhận thêm trạng thái sidebar và khả năng đóng:

```vue
<VDrawerHeader
	:title
	:icon
	:icon-color
	:has-sidebar="!!$slots.sidebar"
	:cancelable
	@cancel="$emit('cancel')"
></VDrawerHeader>
```

Các slot hành động được chia thành:

- `actions:prepend`
- `actions`
- `actions:primary`

Các slot cũ như `actions:append`, `subtitle` và `header:append` vẫn được nối lại để giảm nguy cơ làm hỏng consumer cũ.

### 4.2 Sidebar responsive bằng Teleport

Sidebar được render vào outlet desktop hoặc mobile bằng `Teleport`. Target thay đổi theo breakpoint và trạng thái mobile
sidebar:

```ts
const teleportTarget = computed(() =>
	isMobile.value && mobileSidebarOpen.value ? `#${mobileOutletId}` : `#${desktopOutletId}`,
);
```

Project đích phải có:

```ts
import { useBreakpoints } from '@vueuse/core';
import { computed, provide, ref, useId, useTemplateRef } from 'vue';
import { BREAKPOINTS } from '@/constants';
```

### 4.3 Kích thước drawer

Drawer được mở rộng dựa trên kích thước form của theme:

```scss
.v-drawer {
	max-inline-size: calc(
		var(--content-padding) * 2 + var(--form-column-max-width) * 2 + var(--theme--form--column-gap) + 2.8125rem
	);
	background-color: var(--theme--background-subdued);

	@include mixins.breakpoint-up('lg') {
		inline-size: calc(100% - 3.625rem);
	}
}
```

### 4.4 Nền, border và bo góc của form

Header không có border. Border được đặt trên `.main`:

```scss
.main {
	background-color: var(--theme--background);
	border-block-start: var(--theme--border-width) solid var(--theme--border-color-subdued);

	&.has-sidebar {
		@include mixins.breakpoint-up('lg') {
			border-inline-start: var(--theme--border-width) solid var(--theme--border-color-subdued);
			border-start-start-radius: var(--theme--border-radius);
		}
	}
}
```

Không thêm `border-block-end` vào `.header-bar`, nếu không sẽ xuất hiện đường kẻ xuyên qua cả header.

## 5. Thay đổi chính trong `v-drawer-header.vue`

Header dùng flex với hai cell:

- `.cell.start`: icon và title, co giãn theo chiều ngang.
- `.cell.end`: action và nút close, không co lại.

Nền header:

```scss
.header-bar {
	display: flex;
	align-items: center;
	gap: var(--header-bar-gap);
	block-size: var(--header-bar-height);
	padding-inline: var(--content-padding);
	background-color: var(--theme--background-subdued);
}
```

### Căn icon và title

Không dùng absolute positioning để căn giữa cả cụm theo chiều ngang. Cụm vẫn nằm ở start:

```scss
.title-outer-prepend {
	display: flex;
	align-items: center;
	align-self: center;
	margin-inline-end: 0.25rem;
}

.title-container {
	position: relative;
	display: flex;
	align-items: center;
	align-self: center;
	overflow: hidden;
}
```

Title hiện được hạ xuống `0.25rem` để căn giữa quang học với icon:

```scss
.title {
	display: flex;
	align-items: center;
	position: relative;
	inset-block-start: 0.25rem;
}
```

Đây là giá trị tinh chỉnh theo font và icon hiện tại. Khi áp dụng sang project khác:

- Nếu title còn cao: tăng từng `0.0625rem` (1px).
- Nếu title xuống thấp: giảm từng `0.0625rem`.
- Không dùng `justify-content: center` hoặc `position: absolute; left: 50%` vì sẽ căn giữa cả cụm theo chiều ngang, sai
  mục tiêu.

Typography của title:

```scss
.title:deep(.type-title) {
	--title-block-size: 1.375rem;
	font-family: var(--theme--header--title--font-family);
	font-size: 0.875rem;
	font-weight: 600;
	color: var(--theme--foreground-accent);
	block-size: var(--title-block-size);
	line-height: var(--title-block-size);
}
```

## 6. Thay đổi màn hình New Collection

Các icon action cũ được thay bằng `VButton` có text trong slot `actions:primary`:

```vue
<template #actions:primary>
	<VButton
		v-if="currentTab[0] === 'collection_setup'"
		:disabled="!collectionName || collectionName.length === 0"
		small
		@click="currentTab = ['optional_system_fields']"
	>
		{{ $t('next') }}
	</VButton>

	<VButton v-if="currentTab[0] === 'optional_system_fields'" :loading="saving" small @click="save">
		{{ $t('finish_setup') }}
	</VButton>
</template>
```

Import tương ứng:

```ts
import VButton from '@/components/v-button.vue';
```

Xóa import `PrivateViewHeaderBarActionButton` nếu không còn sử dụng.

### Padding form

Form hiện tăng padding thêm `1.5rem` so với `--content-padding`:

```scss
.content {
	--new-collection-content-padding: calc(var(--content-padding) + 1.5rem);
	padding: var(--new-collection-content-padding);
	padding-block-end: var(--new-collection-content-padding);
}
```

Nếu project khác có chiều rộng drawer hoặc token theme khác, nên điều chỉnh biến cục bộ này thay vì hard-code padding
cho từng cạnh.

## 7. Quy trình áp dụng UI backport cho project khác

1. Xác nhận project đích đang dùng Directus 11.x và kiểm tra cấu trúc ba file có tương đồng hay không.
2. Tạo branch riêng và lưu lại diff hiện tại của project đích.
3. Port `v-drawer-header.vue` trước.
4. Port `v-drawer.vue`, giữ lại các props/slots custom mà fork đích đang sử dụng.
5. Port riêng `new-collection.vue` nếu cần giao diện nút và padding giống bản tham chiếu.
6. Port `module-bar-button.vue` và cập nhật `module-bar.vue` nếu cần icon selected giống Directus 12.
7. Chạy formatter và typecheck/lint nếu project có script tương ứng.
8. Build app.
9. Restart Directus, mở drawer/navigation và hard refresh trình duyệt.
10. Kiểm tra cả light theme, dark theme và các breakpoint desktop/mobile.

Lệnh build đã dùng cho source hiện tại:

```powershell
pnpm --filter @directus/app build
```

Sau khi restart, kiểm tra:

```text
http://localhost:8055/server/health
```

Healthcheck phải trả HTTP `200`. Trong trình duyệt dùng `Ctrl + Shift + R` để tránh bundle cũ trong cache.

## 8. Checklist kiểm thử regression

- Drawer tạo collection mở và đóng bình thường.
- Phím `Esc` đóng drawer khi `cancelable` bật.
- Nút close hiển thị đúng ở cuối header.
- Nút `Next` disabled khi collection name trống.
- Chuyển tab và `Finish Setup` vẫn gọi hàm `save`.
- Sidebar desktop hiển thị đúng và không bị duplicate DOM.
- Mobile sidebar mở/đóng đúng, overlay đóng sidebar khi click.
- Header không có border.
- Form có border trên và trái, nền trắng và bo góc trên-trái.
- Icon/title ở đầu header và cân giữa theo chiều dọc.
- Drawer không tràn màn hình ở độ rộng nhỏ.
- Các drawer khác dùng `VDrawer` không mất slot hoặc action tùy biến.
- Light và dark theme đều dùng đúng token màu, không hard-code màu trắng/đen.

## 9. Các rủi ro và lưu ý

### Thay đổi component dùng chung

`v-drawer.vue` và `v-drawer-header.vue` là component dùng chung. Việc sửa chúng có thể thay đổi mọi drawer, không chỉ
New Collection. Không nên chỉ test một màn hình.

### Khác biệt giữa các fork

Một fork khác có thể đã thêm props, slots hoặc class riêng. Không thay thế file một cách máy móc; cần merge theo diff và
giữ compatibility layer cần thiết.

### CSS theme override không thay thế layout source

Các theme variable chỉ đổi token như màu sắc, radius và typography. Chúng không thể tự thay đổi hoàn toàn DOM hierarchy,
vị trí header/sidebar hoặc slot action. Những khác biệt layout này phải được sửa trong Vue/SCSS component như tài liệu
trên.

### Cache asset

Nếu admin trả HTML cho request `.js`, hoặc UI vẫn giống bundle cũ, kiểm tra lại build output, restart server và hard
refresh. File asset hash sẽ thay đổi sau mỗi build thành công.

## 10. Cách lấy UI patch chính xác từ source hiện tại

Để xuất patch và áp dụng có kiểm soát ở project khác:

```powershell
# Đưa file mới vào intent-to-add để git diff bao gồm nội dung file
git add -N app/src/views/private/components/module-bar-button.vue

git diff -- `
  app/src/components/v-drawer.vue `
  app/src/components/v-drawer-header.vue `
  app/src/modules/settings/routes/data-model/new-collection.vue `
  app/src/views/private/components/module-bar.vue `
  app/src/views/private/components/module-bar-button.vue `
  app/src/views/private/private-view/components/private-view-main.vue `
  app/src/views/private/private-view/components/private-view-root.vue `
  app/src/views/private/private-view/components/private-view-nav.vue `
  app/src/views/private/private-view/components/private-view-nav-footer.vue `
  app/src/views/private/private-view/components/private-view-nav-project-name.vue `
  app/src/views/private/private-view/components/private-view-sidebar.vue `
  app/src/views/private/private-view/components/private-view-header-bar.vue `
  app/src/views/private/private-view/components/private-view-header-bar-action-button.vue `
  app/src/views/private/components/search-input.vue `
  app/src/modules/settings/components/navigation.vue `
  app/src/modules/settings/routes/data-model/collections/collections.vue `
  > directus-v12-ui-backport.patch
```

`git add -N` không stage nội dung file; lệnh chỉ giúp `git diff` nhận biết file mới khi tạo patch.

Ở project đích, kiểm tra trước khi áp dụng:

```powershell
git apply --check directus-v12-ui-backport.patch
```

Nếu `--check` thành công:

```powershell
git apply directus-v12-ui-backport.patch
```

Nếu patch không áp dụng sạch, merge thủ công theo từng phần và ưu tiên giữ API custom của project đích.

## 11. Module sidebar icon selected theo Directus 12

Sau phần drawer, navigation rail bên trái cũng được backport để trạng thái selected giống Directus 12:

- Directus 11 cũ dùng `VButton x-large tile`, khiến nền active phủ toàn bộ chiều rộng rail.
- Directus 12 dùng một `VButton small`, nên nền active chỉ là ô sáng bo góc quanh icon.
- Vùng click vẫn được mở rộng bằng pseudo-element, vì vậy nút nhỏ hơn về hình ảnh nhưng không khó bấm.

Các file liên quan:

1. `app/src/views/private/components/module-bar.vue`
2. `app/src/views/private/components/module-bar-button.vue` (file mới)

Trong `module-bar.vue`, thay `VButton` bằng `ModuleBarButton`, bỏ các props `x-large` và `tile`, đồng thời cập nhật
layout:

```scss
.module-bar {
	--module-bar-width: 3.375rem;
	--module-bar-gap: 1.375rem;
	inline-size: var(--module-bar-width);
}

.modules {
	display: flex;
	flex-direction: column;
	align-items: center;
	padding-block: calc(var(--module-bar-gap) / 2);
	gap: var(--module-bar-gap);
}
```

`module-bar-button.vue` render nút icon nhỏ:

```vue
<VButton v-bind="$props" icon small @click="$emit('click', $event)">
	<slot />
</VButton>
```

Màu normal, hover và active vẫn lấy hoàn toàn từ theme token:

```scss
.v-button {
	--v-button-color: var(--theme--navigation--modules--button--foreground);
	--v-button-color-hover: var(--theme--navigation--modules--button--foreground-hover);
	--v-button-color-active: var(--theme--navigation--modules--button--foreground-active);
	--v-button-background-color: var(--theme--navigation--modules--button--background);
	--v-button-background-color-hover: var(--theme--navigation--modules--button--background-hover);
	--v-button-background-color-active: var(--theme--navigation--modules--button--background-active);
}
```

Mở rộng hit area mà không làm nền selected lớn lên:

```scss
.v-button :deep(.button)::before {
	--hit-area: calc(-1 * var(--module-bar-gap) / 2);

	content: '';
	position: absolute;
	inset: var(--hit-area);
}
```

Checklist kiểm tra thêm:

- Icon selected có nền sáng bo góc, không còn nền phủ toàn bộ hàng.
- Màu icon active đúng ở light và dark theme.
- Tooltip vẫn hiển thị bên phải.
- Click vào khoảng trống xung quanh icon vẫn điều hướng được.
- Logo, notification và avatar ở module bar không bị thay đổi layout.

## 12. Left/right menu và header toolbar theo Directus 12

Shell của Private View được cập nhật để gần với cấu trúc Directus 12:

- Header toolbar đứng ngoài vùng nội dung cuộn.
- Header dùng nền shell trong suốt và không tự vẽ bottom border.
- Main content và right sidebar nằm trong một split panel bên dưới header.
- Split panel vẽ border phía trên và phía trái, đồng thời bo góc trên-trái.
- Khi menu trái collapsed, border trái và bo góc được bỏ để content nối sát module rail.
- Menu trái và root split dùng `--theme--shell--background`.
- Border giữa main content và right sidebar được vẽ ở split panel, không vẽ trùng trong sidebar.

Các file liên quan:

1. `app/src/views/private/private-view/components/private-view-main.vue`
2. `app/src/views/private/private-view/components/private-view-root.vue`
3. `app/src/views/private/private-view/components/private-view-nav.vue`
4. `app/src/views/private/private-view/components/private-view-sidebar.vue`
5. `app/src/views/private/private-view/components/private-view-header-bar.vue`

### Header nằm ngoài vùng scroll

`PrivateViewHeaderBar` được render trước `SplitPanel` trong `private-view-main.vue`. Các slot cũ của fork vẫn được giữ,
bao gồm `actions:append` và `headline`, để tránh làm hỏng consumer Directus 11.

### Main split border và background

```scss
.main-split {
	flex: 1;
	min-block-size: 0;
	position: relative;
	border-block-start: var(--theme--shell--border-width) solid var(--theme--shell--border-color);
	border-inline-start: var(--theme--shell--border-width) solid var(--theme--shell--border-color);
	border-start-start-radius: var(--theme--border-radius);
	overflow: hidden;
	background: var(--theme--background);

	&.nav-collapsed {
		border-inline-start: none;
		border-start-start-radius: 0;
	}
}
```

Border ngăn cách right sidebar:

```scss
.main-split:deep(> .sp-start) {
	@include mixins.breakpoint-up('sm') {
		border-inline-end: var(--theme--sidebar--border-width) solid var(--theme--sidebar--border-color);
	}
}
```

### Header toolbar

```scss
.header-bar {
	position: relative;
	background-color: transparent;
	border-block-end: none;
	block-size: var(--header-bar-height);
	flex-shrink: 0;
}
```

### Lưu ý về kích thước menu

Độ rộng left và right menu được lưu trong local storage (`nav-bar-size`, `sidebar-size`). Nếu project đã từng resize
menu, giao diện có thể lệch vài pixel so với ảnh tham chiếu dù CSS đúng. Có thể kéo resize về kích thước mong muốn hoặc
xóa riêng hai key này để dùng lại giá trị mặc định.

Checklist kiểm tra thêm:

- Header luôn cố định phía trên, chỉ nội dung bên dưới cuộn.
- Border trên bắt đầu tại main content và chạy qua right sidebar.
- Góc trên-trái của main content được bo khi left menu mở.
- Không có double border ở left/right sidebar.
- Toggle left và right menu vẫn hoạt động.
- Resize handle của cả hai menu vẫn hoạt động.
- Các toolbar action, tooltip và slot cũ vẫn hiển thị.
- Kiểm tra Content, Files, Settings, Data Model và màn hình item detail.

## 13. Left navigation header và footer

Left navigation được tinh chỉnh thêm để giống Directus 12:

- Project header dùng nền trong suốt, không có border riêng.
- Navigation dùng flex column; danh sách ở giữa tự cuộn độc lập.
- Footer `Powered by Directus` cố định ở cuối menu.
- Mục `Directus <version>` được xóa khỏi danh sách Settings vì branding/version không còn nằm trong danh sách điều
  hướng.
- Footer mở `https://directus.io` trong tab mới với `rel="noopener noreferrer"`.

Các file liên quan:

1. `app/src/views/private/private-view/components/private-view-nav.vue`
2. `app/src/views/private/private-view/components/private-view-nav-footer.vue` (file mới)
3. `app/src/views/private/private-view/components/private-view-nav-project-name.vue`
4. `app/src/modules/settings/components/navigation.vue`

Layout chính:

```scss
.module-nav {
	display: flex;
	flex-direction: column;
}

.module-nav-content {
	flex: 1;
	min-block-size: 0;
	overflow: hidden auto;
}
```

Project header:

```scss
.project-info {
	flex-shrink: 0;
	padding-inline: 1.25rem 0.75rem;
	background: transparent;
}
```

Lưu ý: Directus 12 có thể có mục `/settings/license`. Không thêm mục này vào fork nếu project không có route tương ứng,
vì nó sẽ dẫn đến trang 404. Việc backport giao diện không tự cung cấp tính năng licensing của version mới.

Checklist kiểm tra thêm:

- Danh sách navigation cuộn nhưng project header và footer vẫn đứng yên.
- Footer không che `Report Bug` hoặc `Request Feature`.
- Footer hiển thị đúng trong light/dark theme.
- Link footer mở tab mới.
- Không còn mục version Directus ở cuối Settings list.
- Project name và nút collapse căn giữa theo chiều dọc.

## 14. Shell color, main border và header separator

Ba tinh chỉnh bổ sung giúp Private View gần Directus 12 hơn:

### Left menu và toolbar shell xám hơn

`private-view-nav.vue` và `.root-split` trong `private-view-root.vue` dùng:

```scss
background: var(--theme--background-subdued);
```

Không hard-code mã màu để light/dark theme tiếp tục hoạt động.

### Border rõ cho phần main

Các shell border token của fork có thể trong suốt hoặc quá nhạt. Main split chuyển sang token border chung:

```scss
.main-split {
	border-block-start: var(--theme--border-width) solid var(--theme--border-color-subdued);
	border-inline-start: var(--theme--border-width) solid var(--theme--border-color-subdued);
}
```

### Separator giữa left menu header và toolbar header

Khi left navigation đang mở, toolbar không có `.nav-toggle`. Một pseudo-element được đặt ở đầu toolbar để tạo separator
dọc ngắn:

```scss
.header-bar {
	--separator-size: 1.5rem;
	--separator-border: var(--theme--border-width) solid var(--theme--border-color-accent);
}

.header-bar:not(:has(.nav-toggle))::before {
	content: '';
	position: absolute;
	inset-block-start: 50%;
	inset-inline-start: 0;
	block-size: var(--separator-size);
	border-inline-end: var(--separator-border);
	transform: translateY(-50%);
}
```

Khi left menu collapsed, `.nav-toggle` xuất hiện nên separator này tự ẩn, tránh trùng với nút mở menu.

## 15. Header toolbar buttons và right sidebar toggle

Toolbar action được cập nhật gần Directus 12:

- Icon button không còn dùng `rounded`; trạng thái mặc định là ô bo góc theo theme.
- `variant="ghost"` có nền trong suốt ở default và nền accent khi hover/active.
- `PrivateViewHeaderBarActionButton` hỗ trợ `label`; khi có label sẽ hiển thị nút chữ thay cho icon.
- Data Model đổi nút `+` thành nút `Create`.
- Right sidebar toggle luôn được render để có thể đóng và mở lại sidebar.
- Search button dùng radius của theme, border mặc định trong suốt và nền accent khi hover.

Các file liên quan:

1. `app/src/views/private/private-view/components/private-view-header-bar-action-button.vue`
2. `app/src/views/private/private-view/components/private-view-header-bar.vue`
3. `app/src/views/private/components/search-input.vue`
4. `app/src/modules/settings/routes/data-model/collections/collections.vue`

Ghost action variables:

```scss
.header-button.ghost {
	--v-button-color: var(--theme--foreground);
	--v-button-color-hover: var(--theme--foreground-accent);
	--v-button-background-color: transparent;
	--v-button-background-color-hover: var(--theme--background-accent);
	--v-button-background-color-active: var(--theme--background-accent);
}
```

Nút Create:

```vue
<PrivateViewHeaderBarActionButton :to="{ name: 'settings-add-new' }" icon="add" :label="$t('create')" />
```

Right sidebar toggle không dùng điều kiện `v-if`:

```vue
<PrivateViewHeaderBarActionButton
	:icon="sidebarStore.collapsed ? 'right_panel_open' : 'right_panel_close'"
	variant="ghost"
	@click="sidebarStore.toggle"
/>
```

Checklist kiểm tra thêm:

- Search và create-folder mặc định trong suốt, hover có nền xám.
- Nút `Create` điều hướng tới màn hình tạo collection.
- Right sidebar toggle luôn hiển thị ở trạng thái open và collapsed.
- Tooltip của icon action vẫn hoạt động.
- Các toolbar khác dùng component cũ không bị mất icon hoặc trạng thái loading/disabled.

## 16. Icon size, compact actions và right sidebar colors

### Tăng kích thước toolbar icon

`PrivateViewHeaderBarActionButton` không truyền prop `small` vào `VIcon`, vì vậy search/create-folder/right-sidebar
toggle dùng kích thước icon mặc định (khoảng 24px theo theme).

Search input cũng bỏ prop `small` và dùng:

```scss
--icon-size: var(--icon-size-default, 1.5rem);
```

### Giảm chiều rộng Create và drawer Next

Button `small` mặc định có `min-width: 6.75rem`, nên chỉ thay padding không đủ làm nút gọn hơn. Header action có label
và drawer primary action dùng:

```scss
--v-button-min-width: 5.5rem;
padding-inline: 0.875rem;
```

Selector header action:

```scss
.header-button.has-label :deep(.button.small) {
	/* ... */
}
```

Selector drawer action:

```scss
.cell.end :deep(.button.small:not(.icon)) {
	/* ... */
}
```

### Màu right sidebar khi collapsed và expanded

Các theme token sidebar của fork được override cục bộ trên `.sidebar`, vì vậy cả accordion section và AI footer đều kế
thừa màu giống nhau:

```scss
.sidebar {
	--theme--sidebar--background: var(--theme--background);
	--theme--sidebar--section--toggle--background: var(--theme--background);
	--theme--sidebar--section--toggle--border-color: var(--theme--border-color-subdued);
	--theme--sidebar--section--toggle--foreground: var(--theme--foreground-accent);
	background-color: var(--theme--background);
}
```

Các giá trị vẫn dùng theme variable nên hoạt động ở light và dark mode.

## 17. Kích thước icon menu trái và icon đầu toolbar

### Icon thu gọn menu trái

Trong `private-view-nav-project-name.vue`, bỏ prop `small` khỏi icon `left_panel_close`. Icon vì vậy dùng kích thước mặc
định của `VIcon` (khoảng 24px), đồng nhất với Directus mới:

```vue
<VIcon name="left_panel_close" clickable @click="navigationStore.toggle" />
```

Đồng bộ màu với toggle sidebar phải bằng foreground token dùng cho các ghost action:

```scss
.nav-toggle {
	--v-icon-color: var(--theme--foreground);
}
```

### Icon module ở đầu toolbar

Trong `private-view-header-bar-icon.vue`, render trực tiếp `VIcon` thay cho wrapper hình tròn. Icon module dùng màu
primary và kích thước mặc định:

```vue
<VIcon v-else-if="icon" :name="icon" :color="iconColor" class="icon-only" />
```

```scss
.icon-only {
	--v-icon-color: var(--theme--primary);
}
```

Nút Back vẫn dùng component action chung với variant `ghost`, để giữ cùng kích thước và trạng thái hover với các nút
toolbar khác.

Các file liên quan:

1. `app/src/views/private/private-view/components/private-view-nav-project-name.vue`
2. `app/src/views/private/private-view/components/private-view-header-bar-icon.vue`

### Căn giữa Search khi hover

Khi Search đang đóng và không có filter, dùng vùng bấm vuông `2rem` để khớp `VButton small`, `box-sizing: border-box`,
bỏ margin bù của icon và căn giữa bằng flex. Selector chỉ áp dụng ở trạng thái đóng nên không ảnh hưởng layout khi input
Search mở rộng:

```scss
&:not(.active):not(.has-content):not(.filter-active):not(.show-filter) {
	box-sizing: border-box;
	justify-content: center;
	inline-size: var(--button-size);
	min-block-size: var(--button-size);

	input,
	.spacer {
		display: none;
	}

	.icon-search {
		margin: 0;
	}
}
```

### Header một dòng giống version mới

Ẩn slot headline/subheading (ví dụ `Settings`) và hiển thị title theo kiểu compact một dòng:

```scss
.headline {
	display: none;
}

.title :deep(.type-title) {
	color: var(--theme--foreground);
	font-size: 0.875rem;
	font-weight: 600;
	line-height: 1.5;
}
```

Khoảng cách icon module–title được giảm `0.25rem` bằng negative end margin trên `.title-outer-prepend`. Button toolbar
có label (như `Create`) nhận thêm `margin-inline-start: 0.25rem`, tạo khoảng nghỉ với nhóm icon-only mà không làm giãn
khoảng cách giữa các icon.

Thay đổi nằm trong `private-view-header-bar.vue`, vì vậy được áp dụng nhất quán cho các module dùng private view header
chứ không chỉ Data Model.

Khi Search đóng, không gắn click riêng cho `VIcon`. Toàn bộ vùng `.search-input` là click target; bật state trước rồi
focus ở `nextTick`, vì input đang `display: none` khi đóng:

```ts
function activate() {
	active.value = true;
	nextTick(() => input.value?.focus());
}
```

Khoảng cách giữa các toolbar action dùng `gap: 0.25rem`. Search đóng dùng `cursor: pointer`, vì toàn bộ vùng vuông là
click target.

## Primary color customization notes

The current backport keeps the existing Directus visual style. Material Flat styling is intentionally excluded and
should be developed in a separate branch or folder.

- The restored primary/project color is `#6644FF`.
- Theme components continue to consume `--project-color` through `--theme--primary`.
- Existing installations must update `axis_settings.project_color` (or **Settings → Appearance → Project Color**).
- Imported theme overrides may still contain hard-coded `#6644FF` values. Replace these recursively in both
  `theme_light_overrides` and `theme_dark_overrides`; changing only `project_color` affects only properties that
  reference `var(--project-color)`.
- Existing projects can change the accent from the Appearance UI without rebuilding the app.

### Đổi màu chủ đạo hoàn toàn từ Appearance UI

Cách này đã được kiểm chứng với **Light Theme Customization** và không cần sửa hoặc build lại source.

1. Vào **Settings → Appearance → Branding → Project Color** và chọn màu chủ đạo.
2. Mở menu của **Light Theme Customization** rồi chọn **Edit Raw Value**.
3. Giữ nguyên toàn bộ JSON hiện tại để không làm mất font, spacing, navigation và các tùy chỉnh đã backport.
4. Thay mọi mã màu chủ đạo hard-code, ví dụ `#6644FF`, bằng `var(--project-color)`.
5. Nhấn **Done**, sau đó lưu Appearance.

Các thuộc tính chính nên tham chiếu biến màu như sau:

```json
{
	"primary": "var(--project-color)",
	"primaryAccent": "color-mix(in srgb, var(--project-color), #2e3c43 25%)",
	"primaryBackground": "color-mix(in srgb, #fff, var(--project-color) 10%)",
	"primarySubdued": "color-mix(in srgb, #fff, var(--project-color) 50%)"
}
```

Các giá trị nằm sâu trong theme cũng phải dùng biến, đặc biệt là:

- `form.field.input.borderColorFocus`
- `form.field.input.boxShadowFocus`
- `navigation.list.icon.foreground`
- `navigation.list.icon.foregroundActive`
- `navigation.list.icon.foregroundHover`
- `public.art.primary`
- `public.form.field.input.borderColorFocus`
- `sidebar.section.form.field.input.borderColorFocus`
- `banner.avatar.foreground`

Thực hiện tương tự với **Dark Theme Customization**. Sau khi cả Light và Dark đều tham chiếu `var(--project-color)`, chỉ
cần đổi Project Color trên UI là button, icon, focus, selected state và các màu primary liên quan sẽ đổi theo. Không cần
restart server hay build lại app.
