<!-- 宋式窗棂分隔条，用于页脚上方装饰 -->
<script setup>
defineProps({
  tone: {
    type: String,
    default: 'light'
  }
})
</script>

<template>
  <div class="lattice-divider" :class="`tone-${tone}`" aria-hidden="true">
    <svg preserveAspectRatio="none" viewBox="0 0 560 36">
      <defs>
        <pattern
            id="latticePattern"
            width="56"
            height="36"
            patternUnits="userSpaceOnUse"
        >
          <path
              d="M0 4 H56 M0 32 H56
                 M9 4 V32 M47 4 V32
                 M9 18 H47
                 M18 18 V32 M38 18 V32
                 M28 4 V18"
              fill="none"
              stroke="currentColor"
              stroke-width="1.1"
          />
        </pattern>
      </defs>

      <rect width="560" height="36" fill="url(#latticePattern)" />
    </svg>
  </div>
</template>

<style scoped>
.lattice-divider {
  width: 100%;
  overflow: hidden;
  line-height: 0;
}

.lattice-divider svg {
  width: 100%;
  height: 36px;
  display: block;
}

.tone-light {
  color: rgba(124, 103, 72, 0.26);
}

.tone-deep {
  color: rgba(253, 243, 227, 0.18);
}

.tone-red {
  color: rgba(168, 50, 38, 0.28);
}
</style>
