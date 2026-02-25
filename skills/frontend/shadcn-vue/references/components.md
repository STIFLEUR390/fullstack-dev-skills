# shadcn-vue - Composants

Guide des composants shadcn-vue avec exemples d'utilisation.

## Button

Composant bouton avec variantes et tailles.

```vue
<script setup lang="ts">
import { Button } from '@/components/ui/button'
</script>

<template>
  <div class="flex gap-2">
    <!-- Variantes -->
    <Button variant="default">Default</Button>
    <Button variant="secondary">Secondary</Button>
    <Button variant="destructive">Destructive</Button>
    <Button variant="outline">Outline</Button>
    <Button variant="ghost">Ghost</Button>
    <Button variant="link">Link</Button>
  </div>

  <div class="flex gap-2">
    <!-- Tailles -->
    <Button size="sm">Small</Button>
    <Button size="default">Default</Button>
    <Button size="lg">Large</Button>
    <Button size="icon">
      <Icon name="lucide:search" />
    </Button>
  </div>

  <!-- États -->
  <Button disabled>Disabled</Button>
  <Button as-child>
    <a href="/link">Link as button</a>
  </Button>
</template>
```

## Input

Champ de saisie de texte.

```vue
<script setup lang="ts">
import { Input } from '@/components/ui/input'
import { Label } from '@/components/ui/label'

const email = ref('')
</script>

<template>
  <div class="space-y-2">
    <Label for="email">Email</Label>
    <Input
      id="email"
      v-model="email"
      type="email"
      placeholder="email@example.com"
    />

    <!-- Avec message d'erreur -->
    <Label for="password">Password</Label>
    <Input id="password" type="password" class="border-destructive" />
    <p class="text-sm text-destructive">Password is required</p>
  </div>
</template>
```

## Card

Conteneur pour organiser le contenu.

```vue
<script setup lang="ts">
import {
  Card,
  CardContent,
  CardDescription,
  CardFooter,
  CardHeader,
  CardTitle,
} from '@/components/ui/card'
import { Button } from '@/components/ui/button'
</script>

<template>
  <Card>
    <CardHeader>
      <CardTitle>Card Title</CardTitle>
      <CardDescription>
        Card description goes here
      </CardDescription>
    </CardHeader>
    <CardContent>
      <p>Card content goes here.</p>
    </CardContent>
    <CardFooter>
      <Button>Action</Button>
    </CardFooter>
  </Card>
</template>
```

## Dialog

Fenêtre modale pour les interactions importantes.

```vue
<script setup lang="ts">
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
  DialogTrigger,
} from '@/components/ui/dialog'
import { Button } from '@/components/ui/button'

const isOpen = ref(false)
</script>

<template>
  <Dialog v-model:open="isOpen">
    <DialogTrigger as-child>
      <Button variant="outline">Open Dialog</Button>
    </DialogTrigger>
    <DialogContent>
      <DialogHeader>
        <DialogTitle>Are you sure?</DialogTitle>
        <DialogDescription>
          This action cannot be undone.
        </DialogDescription>
      </DialogHeader>

      <div class="py-4">
        <p>Additional content goes here.</p>
      </div>

      <DialogFooter>
        <Button variant="outline" @click="isOpen = false">
          Cancel
        </Button>
        <Button variant="destructive">Confirm</Button>
      </DialogFooter>
    </DialogContent>
  </Dialog>
</template>
```

## Select

Menu déroulant pour sélectionner une option.

```vue
<script setup lang="ts">
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from '@/components/ui/select'

const framework = ref('vue')
</script>

<template>
  <Select v-model="framework">
    <SelectTrigger class="w-[200px]">
      <SelectValue placeholder="Select a framework" />
    </SelectTrigger>
    <SelectContent>
      <SelectItem value="vue">Vue</SelectItem>
      <SelectItem value="nuxt">Nuxt</SelectItem>
      <SelectItem value="react">React</SelectItem>
      <SelectItem value="next">Next.js</SelectItem>
    </SelectContent>
  </Select>
</template>
```

## Table

Tableau pour afficher des données structurées.

```vue
<script setup lang="ts">
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from '@/components/ui/table'

const users = [
  { id: 1, name: 'John Doe', email: 'john@example.com', status: 'Active' },
  { id: 2, name: 'Jane Smith', email: 'jane@example.com', status: 'Inactive' },
]
</script>

<template>
  <Table>
    <TableHeader>
      <TableRow>
        <TableHead>Name</TableHead>
        <TableHead>Email</TableHead>
        <TableHead>Status</TableHead>
        <TableHead class="text-right">Actions</TableHead>
      </TableRow>
    </TableHeader>
    <TableBody>
      <TableRow v-for="user in users" :key="user.id">
        <TableCell class="font-medium">{{ user.name }}</TableCell>
        <TableCell>{{ user.email }}</TableCell>
        <TableCell>{{ user.status }}</TableCell>
        <TableCell class="text-right">
          <Button variant="ghost" size="sm">Edit</Button>
        </TableCell>
      </TableRow>
    </TableBody>
  </Table>
</template>
```

## Tabs

Navigation par onglets.

```vue
<script setup lang="ts">
import { Tabs, TabsContent, TabsList, TabsTrigger } from '@/components/ui/tabs'

const activeTab = ref('account')
</script>

<template>
  <Tabs v-model="activeTab" class="w-[400px]">
    <TabsList class="grid w-full grid-cols-2">
      <TabsTrigger value="account">Account</TabsTrigger>
      <TabsTrigger value="password">Password</TabsTrigger>
    </TabsList>

    <TabsContent value="account">
      <p>Make changes to your account here.</p>
    </TabsContent>

    <TabsContent value="password">
      <p>Change your password here.</p>
    </TabsContent>
  </Tabs>
</template>
```

## Form avec Validation

Formulaire avec validation utilisant VeeValidate et Zod.

```vue
<script setup lang="ts">
import { useForm } from 'vee-validate'
import { toTypedSchema } from '@vee-validate/zod'
import * as z from 'zod'

import {
  Form,
  FormControl,
  FormField,
  FormItem,
  FormLabel,
  FormMessage,
} from '@/components/ui/form'
import { Button } from '@/components/ui/button'
import { Input } from '@/components/ui/input'

const formSchema = toTypedSchema(z.object({
  username: z.string().min(2).max(50),
  email: z.string().email(),
}))

const form = useForm({
  validationSchema: formSchema,
})

const onSubmit = form.handleSubmit((values) => {
  console.log(values)
})
</script>

<template>
  <Form @submit="onSubmit">
    <FormField v-slot="{ componentField }" name="username">
      <FormItem>
        <FormLabel>Username</FormLabel>
        <FormControl>
          <Input placeholder="Username" v-bind="componentField" />
        </FormControl>
        <FormMessage />
      </FormItem>
    </FormField>

    <FormField v-slot="{ componentField }" name="email">
      <FormItem>
        <FormLabel>Email</FormLabel>
        <FormControl>
          <Input type="email" placeholder="Email" v-bind="componentField" />
        </FormControl>
        <FormMessage />
      </FormItem>
    </FormField>

    <Button type="submit">Submit</Button>
  </Form>
</template>
```

## Sheet

Panneau latéral coulissant.

```vue
<script setup lang="ts">
import {
  Sheet,
  SheetContent,
  SheetDescription,
  SheetHeader,
  SheetTitle,
  SheetTrigger,
} from '@/components/ui/sheet'
import { Button } from '@/components/ui/button'

const isOpen = ref(false)
</script>

<template>
  <Sheet v-model:open="isOpen">
    <SheetTrigger as-child>
      <Button variant="outline">Open Sheet</Button>
    </SheetTrigger>
    <SheetContent side="right">
      <SheetHeader>
        <SheetTitle>Edit Profile</SheetTitle>
        <SheetDescription>
          Make changes to your profile here.
        </SheetDescription>
      </SheetHeader>

      <div class="py-4">
        <!-- Form content -->
      </div>
    </SheetContent>
  </Sheet>
</template>
```

## Alert (Sonner)

Notifications toast.

```vue
<script setup lang="ts">
import { toast } from 'vue-sonner'
import { Button } from '@/components/ui/button'

function showToast() {
  toast.success('Event created successfully', {
    description: 'Monday, January 3rd at 6:00pm',
    action: {
      label: 'Undo',
      onClick: () => console.log('Undo'),
    },
  })
}
</script>

<template>
  <div>
    <Button @click="showToast">Show Toast</Button>

    <!-- Dans app.vue -->
    <Sonner position="top-right" />
  </div>
</template>
```

## Combinaison de Composants

```vue
<script setup lang="ts">
import {
  Card,
  CardContent,
  CardDescription,
  CardHeader,
  CardTitle,
} from '@/components/ui/card'
import { Input } from '@/components/ui/input'
import { Label } from '@/components/ui/label'
import { Button } from '@/components/ui/button'
import { Checkbox } from '@/components/ui/checkbox'
</script>

<template>
  <Card class="mx-auto max-w-sm">
    <CardHeader>
      <CardTitle class="text-xl">Sign Up</CardTitle>
      <CardDescription>
        Enter your information to create an account
      </CardDescription>
    </CardHeader>

    <CardContent>
      <div class="grid gap-4">
        <div class="grid gap-2">
          <Label for="email">Email</Label>
          <Input id="email" type="email" placeholder="m@example.com" />
        </div>

        <div class="grid gap-2">
          <Label for="password">Password</Label>
          <Input id="password" type="password" />
        </div>

        <div class="flex items-center gap-2">
          <Checkbox id="terms" />
          <Label for="terms" class="text-sm font-normal">
            Accept terms and conditions
          </Label>
        </div>

        <Button class="w-full">Create an account</Button>
      </div>
    </CardContent>
  </Card>
</template>
```

## Checklist d'Utilisation

- [ ] Importer depuis `@/components/ui/`
- [ ] Utiliser les variantes standards (default, outline, ghost, etc.)
- [ ] Ajouter des labels pour l'accessibilité
- [ ] Tester le clavier et la navigation
- [ ] Vérifier le responsive mobile
