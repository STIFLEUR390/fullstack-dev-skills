# Design Systems - Composants

Composants de base et leur implémentation standard.

## Bouton

Le composant button suit les variantes standards.

### Implémentation

```vue
<!-- Button.vue -->
<script setup lang="ts">
import { cva, type VariantProps } from 'class-variance-authority'

const buttonVariants = cva(
  'inline-flex items-center justify-center whitespace-nowrap rounded-md text-sm font-medium ring-offset-background transition-colors focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2 disabled:pointer-events-none disabled:opacity-50',
  {
    variants: {
      variant: {
        default: 'bg-primary text-primary-foreground hover:bg-primary/90',
        destructive: 'bg-destructive text-destructive-foreground hover:bg-destructive/90',
        outline: 'border border-input bg-background hover:bg-accent hover:text-accent-foreground',
        secondary: 'bg-secondary text-secondary-foreground hover:bg-secondary/80',
        ghost: 'hover:bg-accent hover:text-accent-foreground',
        link: 'text-primary underline-offset-4 hover:underline',
      },
      size: {
        default: 'h-10 px-4 py-2',
        sm: 'h-9 rounded-md px-3',
        lg: 'h-11 rounded-md px-8',
        icon: 'h-10 w-10',
      },
    },
    defaultVariants: {
      variant: 'default',
      size: 'default',
    },
  }
)

interface Props {
  variant?: VariantProps<typeof buttonVariants>['variant']
  size?: VariantProps<typeof buttonVariants>['size']
  disabled?: boolean
  type?: 'button' | 'submit' | 'reset'
}

const props = withDefaults(defineProps<Props>(), {
  variant: 'default',
  size: 'default',
  disabled: false,
  type: 'button',
})
</script>

<template>
  <button
    :type="type"
    :class="buttonVariants({ variant, size })"
    :disabled="disabled"
  >
    <slot />
  </button>
</template>
```

### Utilisation

```vue
<Button>Default</Button>
<Button variant="destructive">Delete</Button>
<Button variant="outline">Cancel</Button>
<Button variant="ghost">Ghost</Button>
<Button variant="link">Link</Button>

<Button size="sm">Small</Button>
<Button size="lg">Large</Button>
<Button size="icon"><Icon /></Button>
```

## Input

Champ de saisie avec support pour les états d'erreur.

### Implémentation

```vue
<!-- Input.vue -->
<script setup lang="ts">
import { useVModel } from '@vueuse/core'

interface Props {
  modelValue: string | number
  type?: string
  placeholder?: string
  disabled?: boolean
  error?: boolean
  class?: string
}

const props = withDefaults(defineProps<Props>(), {
  type: 'text',
  disabled: false,
  error: false,
})

const emit = defineEmits<{
  (e: 'update:modelValue', value: string | number): void
}>()

const modelValue = useVModel(props, 'modelValue', emit)
</script>

<template>
  <input
    v-model="modelValue"
    :type="type"
    :placeholder="placeholder"
    :disabled="disabled"
    :class="[
      'flex h-10 w-full rounded-md border bg-background px-3 py-2 text-sm ring-offset-background',
      'file:border-0 file:bg-transparent file:text-sm file:font-medium',
      'placeholder:text-muted-foreground',
      'focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2',
      'disabled:cursor-not-allowed disabled:opacity-50',
      error && 'border-destructive',
      props.class,
    ]"
  />
</template>
```

## Card

Conteneur de contenu avec sections optionnelles.

### Implémentation

```vue
<!-- Card.vue -->
<script setup lang="ts">
interface Props {
  variant?: 'default' | 'outlined' | 'elevated'
  class?: string
}

const props = withDefaults(defineProps<Props>(), {
  variant: 'default',
})
</script>

<template>
  <div
    :class="[
      'rounded-lg bg-card text-card-foreground',
      {
        'border': variant === 'default' || variant === 'outlined',
        'shadow-sm': variant === 'default' || variant === 'elevated',
        'shadow-md': variant === 'elevated',
      },
      props.class,
    ]"
  >
    <slot />
  </div>
</template>

<!-- CardHeader.vue -->
<template>
  <div class="flex flex-col space-y-1.5 p-6">
    <slot />
  </div>
</template>

<!-- CardTitle.vue -->
<script setup lang="ts">
interface Props {
  class?: string
}
</script>

<template>
  <h3 :class="['text-2xl font-semibold leading-none tracking-tight', props.class]">
    <slot />
  </h3>
</template>

<!-- CardDescription.vue -->
<script setup lang="ts">
interface Props {
  class?: string
}
</script>

<template>
  <p :class="['text-sm text-muted-foreground', props.class]">
    <slot />
  </p>
</template>

<!-- CardContent.vue -->
<template>
  <div class="p-6 pt-0">
    <slot />
  </div>
</template>

<!-- CardFooter.vue -->
<template>
  <div class="flex items-center p-6 pt-0">
    <slot />
  </div>
</template>
```

### Utilisation

```vue
<Card>
  <CardHeader>
    <CardTitle>Account</CardTitle>
    <CardDescription>Manage your account settings</CardDescription>
  </CardHeader>
  <CardContent>
    <p>Card content goes here.</p>
  </CardContent>
  <CardFooter>
    <Button>Save</Button>
  </CardFooter>
</Card>
```

## Badge

Petit label ou indicateur.

### Implémentation

```vue
<!-- Badge.vue -->
<script setup lang="ts">
import { cva, type VariantProps } from 'class-variance-authority'

const badgeVariants = cva(
  'inline-flex items-center rounded-full border px-2.5 py-0.5 text-xs font-semibold transition-colors focus:outline-none focus:ring-2 focus:ring-ring focus:ring-offset-2',
  {
    variants: {
      variant: {
        default: 'border-transparent bg-primary text-primary-foreground hover:bg-primary/80',
        secondary: 'border-transparent bg-secondary text-secondary-foreground hover:bg-secondary/80',
        destructive: 'border-transparent bg-destructive text-destructive-foreground hover:bg-destructive/80',
        outline: 'text-foreground',
      },
      size: {
        default: 'px-2.5 py-0.5 text-xs',
        sm: 'px-2 py-0.5 text-xs',
        lg: 'px-3 py-1 text-sm',
      },
    },
    defaultVariants: {
      variant: 'default',
      size: 'default',
    },
  }
)

interface Props {
  variant?: VariantProps<typeof badgeVariants>['variant']
  size?: VariantProps<typeof badgeVariants>['size']
}

const props = withDefaults(defineProps<Props>(), {
  variant: 'default',
  size: 'default',
})
</script>

<template>
  <div :class="badgeVariants({ variant: props.variant, size: props.size })">
    <slot />
  </div>
</template>
```

## Alert

Messages d'alerte pour différentes situations.

### Implémentation

```vue
<!-- Alert.vue -->
<script setup lang="ts">
import { cva, type VariantProps } from 'class-variance-authority'

const alertVariants = cva(
  'relative w-full rounded-lg border p-4 [&>svg~*]:pl-7 [&>svg+div]:translate-y-[-3px] [&>svg]:absolute [&>svg]:left-4 [&>svg]:top-4 [&>svg]:text-foreground',
  {
    variants: {
      variant: {
        default: 'bg-background text-foreground',
        destructive: 'border-destructive/50 text-destructive dark:border-destructive [&>svg]:text-destructive',
        warning: 'border-warning/50 text-warning dark:border-warning [&>svg]:text-warning',
        success: 'border-success/50 text-success dark:border-success [&>svg]:text-success',
      },
    },
    defaultVariants: {
      variant: 'default',
    },
  }
)

interface Props {
  variant?: VariantProps<typeof alertVariants>['variant']
  title?: string
}

const props = withDefaults(defineProps<Props>(), {
  variant: 'default',
})
</script>

<template>
  <div :class="alertVariants({ variant })">
    <slot name="icon">
      <AlertCircle v-if="variant === 'default'" />
      <AlertOctagon v-if="variant === 'destructive'" />
      <AlertTriangle v-if="variant === 'warning'" />
      <CheckCircle v-if="variant === 'success'" />
    </slot>

    <div v-if="title" class="mb-1 font-medium leading-none tracking-tight">
      {{ title }}
    </div>

    <div class="text-sm [&_p]:leading-relaxed">
      <slot />
    </div>
  </div>
</template>
```

## Form Elements

### Label

```vue
<!-- Label.vue -->
<script setup lang="ts">
interface Props {
  for?: string
  required?: boolean
  class?: string
}

const props = withDefaults(defineProps<Props>(), {
  required: false,
})
</script>

<template>
  <label
    :for="for"
    :class="[
      'text-sm font-medium leading-none peer-disabled:cursor-not-allowed peer-disabled:opacity-70',
      props.class,
    ]"
  >
    <slot />
    <span v-if="required" class="text-destructive ml-1">*</span>
  </label>
</template>
```

### Select

```vue
<!-- Select.vue -->
<script setup lang="ts">
import { useVModel } from '@vueuse/core'

interface Props {
  modelValue: string | number
  options: Array<{ value: string | number; label: string }>
  placeholder?: string
  disabled?: boolean
}

const props = withDefaults(defineProps<Props>(), {
  disabled: false,
})

const emit = defineEmits<{
  (e: 'update:modelValue', value: string | number): void
}>()

const modelValue = useVModel(props, 'modelValue', emit)
</script>

<template>
  <select
    v-model="modelValue"
    :disabled="disabled"
    class="flex h-10 w-full items-center justify-between rounded-md border border-input bg-background px-3 py-2 text-sm ring-offset-background placeholder:text-muted-foreground focus:outline-none focus:ring-2 focus:ring-ring focus:ring-offset-2 disabled:cursor-not-allowed disabled:opacity-50"
  >
    <option v-if="placeholder" value="" disabled selected>
      {{ placeholder }}
    </option>
    <option
      v-for="option in options"
      :key="option.value"
      :value="option.value"
    >
      {{ option.label }}
    </option>
  </select>
</template>
```

## Modale

Dialogue modal pour les interactions importantes.

### Structure

```vue
<!-- Dialog.vue - utilise Radix Vue -->
<script setup lang="ts">
import {
  DialogRoot,
  DialogTrigger,
  DialogContent,
  DialogHeader,
  DialogTitle,
  DialogDescription,
  DialogFooter,
} from 'radix-vue'

interface Props {
  open?: boolean
}

const props = defineProps<Props>()
const emit = defineEmits<{
  (e: 'update:open', value: boolean): void
}>()

const open = useVModel(props, 'open', emit)
</script>

<template>
  <DialogRoot v-model:open="open">
    <DialogTrigger as-child>
      <slot name="trigger" />
    </DialogTrigger>

    <DialogContent>
      <DialogHeader>
        <DialogTitle>
          <slot name="title" />
        </DialogTitle>
        <DialogDescription v-if="$slots.description">
          <slot name="description" />
        </DialogDescription>
      </DialogHeader>

      <slot name="content" />

      <DialogFooter v-if="$slots.footer">
        <slot name="footer" />
      </DialogFooter>
    </DialogContent>
  </DialogRoot>
</template>
```

## Checklist de Composant

Pour chaque nouveau composant, vérifier :

- [ ] Suit le pattern de variantes standard
- [ ] Props typées avec TypeScript
- [ ] Slots pour la personnalisation
- [ ] États supportés (disabled, loading, error)
- [ ] Accessibilité (ARIA labels, keyboard navigation)
- [ ] Responsive design
- [ ] Dark mode support
- [ ] Documentation avec exemples
