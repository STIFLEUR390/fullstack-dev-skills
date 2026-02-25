# Nuxt UI Forms

Guide complet pour créer des formulaires avec Nuxt UI et Zod validation.

## Form Basics

### UForm avec Zod

```vue
<script setup lang="ts">
import { z } from 'zod'

const schema = z.object({
  email: z.string().email(),
  password: z.string().min(8),
  remember: z.boolean().optional(),
})

type Schema = z.output<typeof schema>

const state = reactive<Partial<Schema>>({
  email: '',
  password: '',
  remember: false,
})

async function onSubmit(event: FormSubmitEvent<Schema>) {
  // Data est validé et typé
  const data = event.data
  console.log(data)
}
</script>

<template>
  <UForm :state="state" :schema="schema" @submit="onSubmit">
    <UFormGroup label="Email" name="email" required>
      <UInput v-model="state.email" type="email" />
    </UFormGroup>

    <UFormGroup label="Password" name="password" required>
      <UInput v-model="state.password" type="password" />
    </UFormGroup>

    <UFormGroup name="remember">
      <UCheckbox v-model="state.remember" label="Remember me" />
    </UFormGroup>

    <UButton type="submit">Sign in</UButton>
  </UForm>
</template>
```

## FormField Components

### UInput

```vue
<UInput
  v-model="value"
  placeholder="Enter text"
  icon="i-heroicons-magnifying-glass"
  size="md"
/>
```

### UInputMenu (Autocomplete)

```vue
<script setup lang="ts">
const people = [
  { id: 1, name: 'John Doe' },
  { id: 2, name: 'Jane Smith' },
]

const selected = ref()
const search = ref('')
</script>

<template>
  <UInputMenu
    v-model="selected"
    :options="people"
    option-attribute="name"
    placeholder="Search people..."
  >
    <template #label>
      Person
    </template>
  </UInputMenu>
</template>
```

### UInputNumber

```vue
<UInputNumber
  v-model="value"
  :min="0"
  :max="100"
  :step="1"
/>
```

### UInputTags

```vue
<UInputTags
  v-model="tags"
  placeholder="Add tags..."
/>
```

### UInputDate

```vue
<UInputDate
  v-model="date"
  placeholder="Select date"
/>
```

### UInputTime

```vue
<UInputTime
  v-model="time"
  placeholder="Select time"
/>
```

### UPinInput

```vue
<UPinInput
  v-model="pin"
  :length="4"
/>
```

### USelect

```vue
<script setup lang="ts">
const options = [
  { value: 'admin', label: 'Admin' },
  { value: 'user', label: 'User' },
  { value: 'guest', label: 'Guest' },
]

const selected = ref('user')
</script>

<template>
  <USelect
    v-model="selected"
    :options="options"
    placeholder="Select role"
  />
</template>
```

### USelectMenu

```vue
<USelectMenu
  v-model="selected"
  :options="options"
  option-attribute="name"
  searchable
  placeholder="Search..."
/>
```

### UCheckbox

```vue
<UCheckbox v-model="checked" label="Remember me" />
<UCheckbox v-model="checked" color="green" />
```

### UCheckboxGroup

```vue
<script setup lang="ts">
const options = [
  { value: 'javascript', label: 'JavaScript' },
  { value: 'typescript', label: 'TypeScript' },
  { value: 'vue', label: 'Vue' },
]

const selected = ref([])
</script>

<template>
  <UCheckboxGroup
    v-model="selected"
    :options="options"
    legend="Technologies"
  />
</template>
```

### URadioGroup

```vue
<script setup lang="ts">
const options = [
  { value: 'admin', label: 'Admin' },
  { value: 'user', label: 'User' },
  { value: 'guest', label: 'Guest' },
]

const selected = ref('user')
</script>

<template>
  <URadioGroup
    v-model="selected"
    :options="options"
    legend="Role"
  />
</template>
```

### USwitch

```vue
<USwitch v-model="enabled" label="Enable notifications" />
```

### USlider

```vue
<USlider v-model="value" :min="0" :max="100" />
```

### UTextarea

```vue
<UTextarea
  v-model="message"
  placeholder="Enter message"
  :rows="4"
/>
```

### UFileUpload

```vue
<UFileUpload v-model="files" />
```

### UColorPicker

```vue
<UColorPicker v-model="color" />
```

### UCalendar

```vue
<UCalendar v-model="date" />
```

## Zod Validation

### Règles Communes

```ts
import { z } from 'zod'

const schema = z.object({
  // String
  name: z.string().min(3).max(50),

  // Email
  email: z.string().email(),

  // Number
  age: z.number().min(18).max(120),

  // Boolean
  accepted: z.boolean(),

  // Enum
  role: z.enum(['admin', 'user', 'guest']),

  // Optional
  phone: z.string().optional(),

  // Nullable
  bio: z.string().nullable(),

  // Date
  birthdate: z.coerce.date(),

  // Array
  tags: z.array(z.string()).min(1).max(5),

  // Object
  address: z.object({
    street: z.string(),
    city: z.string(),
    zip: z.string(),
  }),

  // Transform
  email: z.string().email().toLowerCase(),

  // Custom validation
  password: z.string()
    .min(8, 'Password must be at least 8 characters')
    .regex(/[A-Z]/, 'Must contain uppercase letter')
    .regex(/[0-9]/, 'Must contain number'),

  // Refine (custom validation)
  confirmPassword: z.string(),
  password: z.string(),
}).refine((data) => data.password === data.confirmPassword, {
  message: "Passwords don't match",
  path: ["confirmPassword"],
})
```

### Messages d'Erreur Personnalisés

```ts
const schema = z.object({
  email: z.string({
    required_error: 'Email is required',
    invalid_type_error: 'Email must be a string',
  }).email({
    message: 'Invalid email address',
  }),
})
```

## Form State

### État Initial

```ts
const state = reactive({
  name: '',
  email: '',
  role: 'user',
})
```

### Loading State

```vue
<template>
  <UForm :state="state" :schema="schema" @submit="onSubmit">
    <UButton :loading="loading" type="submit">
      Submit
    </UButton>
  </UForm>
</template>

<script setup lang="ts">
const loading = ref(false)

async function onSubmit() {
  loading.value = true
  await submitForm()
  loading.value = false
}
</script>
```

### Reset Form

```ts
function resetForm() {
  Object.assign(state, {
    name: '',
    email: '',
    role: 'user',
  })
}
```

## Layout

### Multi-column Form

```vue
<template>
  <UForm :state="state" :schema="schema">
    <UGrid :cols="2">
      <UFormGroup label="First Name" name="firstName">
        <UInput v-model="state.firstName" />
      </UFormGroup>

      <UFormGroup label="Last Name" name="lastName">
        <UInput v-model="state.lastName" />
      </UFormGroup>
    </UGrid>

    <UFormGroup label="Email" name="email">
      <UInput v-model="state.email" />
    </UFormGroup>
  </UForm>
</template>
```

### Form Sections

```vue
<template>
  <UForm :state="state" :schema="schema">
    <!-- Personal Info -->
    <UCard>
      <template #header>Personal Information</template>
      <UFormGroup label="Name" name="name">
        <UInput v-model="state.name" />
      </UFormGroup>
      <UFormGroup label="Email" name="email">
        <UInput v-model="state.email" />
      </UFormGroup>
    </UCard>

    <!-- Address -->
    <UCard>
      <template #header>Address</template>
      <UFormGroup label="Street" name="street">
        <UInput v-model="state.street" />
      </UFormGroup>
      <UFormGroup label="City" name="city">
        <UInput v-model="state.city" />
      </UFormGroup>
    </UCard>
  </UForm>
</template>
```

## Form Actions

### Submit with API

```vue
<script setup lang="ts">
async function onSubmit(event: FormSubmitEvent<Schema>) {
  try {
    const response = await $fetch('/api/users', {
      method: 'POST',
      body: event.data,
    })

    toast.add({
      title: 'Success',
      description: 'User created',
      color: 'green',
    })

    resetForm()
  } catch (error) {
    toast.add({
      title: 'Error',
      description: error.message,
      color: 'red',
    })
  }
}
</script>
```

## Form Validation Patterns

### Dependent Fields

```ts
const schema = z.object({
  hasAddress: z.boolean(),
  street: z.string().optional(),
  city: z.string().optional(),
}).refine((data) => {
  if (data.hasAddress && !data.street) {
    return false
  }
  return true
}, {
  message: "Street is required when address is provided",
  path: ["street"],
})
```

### Conditional Validation

```vue
<script setup lang="ts">
const hasAddress = ref(false)

const schema = computed(() => {
  const base = {
    name: z.string().min(3),
  }

  if (hasAddress.value) {
    return z.object({
      ...base,
      street: z.string().min(5),
      city: z.string().min(2),
    })
  }

  return z.object(base)
})
</script>

<template>
  <UForm :state="state" :schema="schema">
    <UFormGroup label="Name" name="name">
      <UInput v-model="state.name" />
    </UFormGroup>

    <UCheckbox v-model="hasAddress" label="Add address" />

    <template v-if="hasAddress">
      <UFormGroup label="Street" name="street">
        <UInput v-model="state.street" />
      </UFormGroup>

      <UFormGroup label="City" name="city">
        <UInput v-model="state.city" />
      </UFormGroup>
    </template>
  </UForm>
</template>
```

## Resources

- [Nuxt UI Forms](https://ui.nuxt.com/components/form)
- [Zod Documentation](https://zod.dev/)
- [Form Validation Best Practices](https://ui.nuxt.com/components/form-field)
