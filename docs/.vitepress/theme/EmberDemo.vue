<script setup lang="ts">
import EmberMount from './EmberMount.vue';

defineProps<{
  /** Example name: a file in examples/ember/app/examples without extension. */
  name: string;
  /** Fixed height, for examples that fill their container (full-height, sticky headers). Default: auto. */
  height?: string;
}>();
</script>

<template>
  <div class="ember-demo" :class="{ 'ember-demo--fixed': height }" :style="height ? { height } : {}">
    <ClientOnly>
      <EmberMount :name="name" />
      <template #fallback>
        <div class="ember-demo__placeholder">Loading demo…</div>
      </template>
    </ClientOnly>
  </div>
</template>
