# Nuxt UI Components Reference

Guide rapide des composants Nuxt UI les plus utilisés.

## Form Components

### UButton

```vue
<UButton>Default</UButton>
<UButton color="primary">Primary</UButton>
<UButton variant="soft">Soft</UButton>
<UButton variant="outline">Outline</UButton>
<UButton variant="ghost">Ghost</UButton>
<UButton size="xs">XS</UButton>
<UButton size="lg">LG</UButton>
<UButton icon="i-heroicons-star">With Icon</UButton>
<UButton loading>Loading</UButton>
<UButton disabled>Disabled</UButton>
<UButton to="/path">Link</UButton>
<UButton block>Full Width</UButton>
```

### UInput

```vue
<UInput v-model="value" placeholder="Enter text" />
<UInput v-model="value" icon="i-heroicons-magnifying-glass" />
<UInput v-model="value" size="lg" />
<UInput v-model="value" color="primary" />
<UInput v-model="value" disabled />
<UInput v-model="value" type="password" />
<UInput v-model="value" :trailing="true" placeholder="Search..." />
```

### UInputMenu (Autocomplete)

```vue
<UInputMenu v-model="selected" :options="options" />
<UInputMenu v-model="selected" :options="options" option-attribute="name" />
<UInputMenu
  v-model="selected"
  :options="options"
  :search="searchOptions"
/>
```

### USelect

```vue
<USelect v-model="selected" :options="options" />
<USelect v-model="selected" :options="options" placeholder="Choose..." />
<USelect v-model="selected" :options="options" size="lg" />
```

### UCheckbox

```vue
<UCheckbox v-model="checked" label="Remember me" />
<UCheckbox v-model="checked" />
<UCheckbox v-model="checked" color="green" />
```

### UCheckboxGroup

```vue
<UCheckboxGroup v-model="selected" :options="options" />
<UCheckboxGroup
  v-model="selected"
  :options="options"
  option-attribute="name"
/>
```

### URadioGroup

```vue
<URadioGroup v-model="selected" :options="options" />
<URadioGroup
  v-model="selected"
  :options="options"
  option-attribute="label"
/>
```

### USwitch

```vue
<USwitch v-model="enabled" />
<USwitch v-model="enabled" color="primary" />
```

### USlider

```vue
<USlider v-model="value" />
<USlider v-model="value" :min="0" :max="100" />
<USlider v-model="value" :step="10" />
```

### UTextarea

```vue
<UTextarea v-model="value" placeholder="Enter text" />
<UTextarea v-model="value" :rows="4" />
<UTextarea v-model="value" resize />
```

### UForm (with validation)

```vue
<script setup lang="ts">
import { z } from 'zod'

const schema = z.object({
  email: z.string().email(),
  password: z.string().min(8),
})

const state = reactive({
  email: '',
  password: '',
})

async function onSubmit(event) {
  // Form data is validated
  const data = event.data
}
</script>

<template>
  <UForm :state="state" :schema="schema" @submit="onSubmit">
    <UFormGroup label="Email" name="email">
      <UInput v-model="state.email" />
    </UFormGroup>

    <UFormGroup label="Password" name="password">
      <UInput v-model="state.password" type="password" />
    </UFormGroup>

    <UButton type="submit">Submit</UButton>
  </UForm>
</template>
```

### UFormField

```vue
<UFormField label="Name" name="name">
  <UInput v-model="state.name" />
</UFormField>
```

## Data Components

### UTable

```vue
<script setup lang="ts">
const columns = [{
  key: 'id',
  label: 'ID'
}, {
  key: 'name',
  label: 'Name'
}, {
  key: 'email',
  label: 'Email'
}]

const people = [{
  id: 1,
  name: 'John Doe',
  email: 'john@example.com'
}]
</script>

<template>
  <UTable :rows="people" :columns="columns" />
</template>
```

### UAccordion

```vue
<UAccordion>
  <UAccordionItem title="Item 1">
    Content 1
  </UAccordionItem>
  <UAccordionItem title="Item 2">
    Content 2
  </UAccordionItem>
</UAccordion>
```

### UCard

```vue
<UCard>
  <template #header>
    <h3>Card Title</h3>
  </template>

  <p>Card content</p>

  <template #footer>
    <UButton>Action</UButton>
  </template>
</UCard>
```

### UBadge

```vue
<UBadge>Default</UBadge>
<UBadge color="green">Success</UBadge>
<UBadge variant="soft">Soft</UBadge>
<UBadge variant="outline">Outline</UBadge>
```

### UAvatar

```vue
<UAvatar src="/avatar.jpg" />
<UAvatar src="/avatar.jpg" size="sm" />
<UAvatar size="lg">JD</UAvatar>
```

### UAvatarGroup

```vue
<UAvatarGroup :max="3">
  <UAvatar src="/1.jpg" />
  <UAvatar src="/2.jpg" />
  <UAvatar src="/3.jpg" />
  <UAvatar src="/4.jpg" />
</UAvatarGroup>
```

### UChip

```vue
<UChip>Chip</UChip>
<UChip color="primary">Primary</UChip>
<UChip inset>Inset</UChip>
```

### USkeleton

```vue
<USkeleton class="h-12 w-12" />
<USkeleton class="h-4 w-[250px]" />
<USkeleton class="h-4 w-[200px]" />
```

### UProgress

```vue
<UProgress :value="33" />
<UProgress :value="66" color="primary" />
```

### UEmpty

```vue
<UEmpty
  icon="i-heroicons-folder-open"
  title="No items"
  description="Get started by creating a new item."
/>
```

## Overlay Components

### UModal

```vue
<script setup lang="ts">
const isOpen = ref(false)
</script>

<template>
  <UButton @click="isOpen = true">Open</UButton>

  <UModal v-model="isOpen">
    <UCard>
      <template #header>
        <h3>Modal Title</h3>
      </template>

      <p>Modal content</p>
    </UCard>
  </UModal>
</template>
```

### USlideover

```vue
<USlideover v-model="isOpen">
  <UCard>
    <template #header>
      <h3>Slideover Title</h3>
    </template>

    <p>Slideover content</p>
  </UCard>
</USlideover>
```

### UDrawer

```vue
<UDrawer v-model="isOpen" side="right">
  <p>Drawer content</p>
</UDrawer>
```

### UPopover

```vue
<UPopover>
  <UButton>Click me</UButton>

  <template #panel>
    <p>Popover content</p>
  </template>
</UPopover>
```

### UDropdownMenu

```vue
<UDropdownMenu :items="items">
  <UButton>Open menu</UButton>
</UDropdownMenu>
```

### UContextMenu

```vue
<UContextMenu :items="items">
  <div>Right click me</div>
</UContextMenu>
```

### UTooltip

```vue
<UTooltip text="Tooltip text">
  <UButton>Hover me</UButton>
</UTooltip>
```

### UToast

```vue
<script setup lang="ts">
const toast = useToast()

function showToast() {
  toast.add({
    title: 'Success',
    description: 'Item created successfully',
    color: 'green',
  })
}
</script>

<template>
  <UButton @click="showToast">Show Toast</UButton>
</template>
```

## Navigation Components

### ULink

```vue
<ULink to="/about">About</ULink>
<ULink to="/about" inactive-class="text-gray-400">
  About
</ULink>
```

### UTabs

```vue
<UTabs :items="items" />
<UTabs :items="items" orientation="vertical" />
```

### UBreadcrumb

```vue
<UBreadcrumb :items="items" />
```

### UPagination

```vue
<UPagination :total="100" v-model:page="page" />
```

### UCommandPalette

```vue
<UCommandPalette :groups="commands" />
```

## Layout Components

### UContainer

```vue
<UContainer>
  <p>Centered content</p>
</UContainer>
```

### UHeader

```vue
<UHeader>
  <template #logo>
    Logo
  </template>
  <template #right>
    <UButton>Sign in</UButton>
  </template>
</UHeader>
```

### UFooter

```vue
<UFooter>
  <template #top>
    Links
  </template>
  <template #left>
    Copyright
  </template>
  <template #right>
    Social links
  </template>
</UFooter>
```

### UPage

```vue
<UPage>
  <UPageHeader title="Page Title" />
  <UPageBody>
    <p>Page content</p>
  </UPageBody>
</UPage>
```

## Dashboard Components

### UDashboardSidebar

```vue
<UDashboardSidebar>
  <UDashboardSidebarGroup>
    <UDashboardSidebarItem label="Dashboard" icon="i-heroicons-home" />
    <UDashboardSidebarItem label="Settings" icon="i-heroicons-cog" />
  </UDashboardSidebarGroup>
</UDashboardSidebar>
```

### UDashboardNavbar

```vue
<UDashboardNavbar>
  <template #title>
    Dashboard
  </template>
</UDashboardNavbar>
```

## Color Mode Components

### UColorModeButton

```vue
<UColorModeButton />
```

### UColorModeSwitch

```vue
<UColorModeSwitch />
```

## Pour Plus de Détails

Utilisez le MCP Nuxt UI pour obtenir la documentation complète de chaque composant :

```javascript
mcp__nuxt-ui-remote__get_component({
  componentName: "Button"
})
```
