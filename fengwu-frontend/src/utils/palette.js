// 年画色板：分类名映射到主色与浅底色
/**
 * 朱仙镇年画取色：门神红、石青、藤黄、竹青、靛蓝。
 * 用于分类与标签，给"素雅的宋版底"加一点民间年画的饱和度。
 */
export const CATEGORY_PALETTE = {
  非遗工艺: { ink: '#a83226', soft: '#f5dfd8' },
  宋韵文创: { ink: '#33636b', soft: '#ddeae8' },
  传统糕点: { ink: '#a9791f', soft: '#f7e9c9' },
  茶饮特产: { ink: '#2f6656', soft: '#dce8df' },
  地方风味: { ink: '#31406b', soft: '#dfe3ee' }
}

export const FALLBACK_COLOR = { ink: '#7c6748', soft: '#efe6d4' }

export function categoryColor(name) {
  return CATEGORY_PALETTE[name] || FALLBACK_COLOR
}
