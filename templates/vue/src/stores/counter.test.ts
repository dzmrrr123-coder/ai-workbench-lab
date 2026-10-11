import { mount } from '@vue/test-utils'
import { describe, it, expect, beforeEach } from 'vitest'
import { createPinia, setActivePinia } from 'pinia'
import { useCounterStore } from '@/stores/counter'
import HomeView from '@/views/HomeView.vue'

describe('Counter Store', () => {
  beforeEach(() => {
    setActivePinia(createPinia())
  })

  it('starts with count 0', () => {
    const store = useCounterStore()
    expect(store.count).toBe(0)
  })

  it('increments count', () => {
    const store = useCounterStore()
    store.increment()
    expect(store.count).toBe(1)
  })

  it('decrements count', () => {
    const store = useCounterStore()
    store.increment()
    store.increment()
    store.decrement()
    expect(store.count).toBe(1)
  })

  it('resets count', () => {
    const store = useCounterStore()
    store.increment()
    store.increment()
    store.reset()
    expect(store.count).toBe(0)
  })
})

describe('HomeView', () => {
  beforeEach(() => {
    setActivePinia(createPinia())
  })

  it('renders counter from store', () => {
    const wrapper = mount(HomeView)
    expect(wrapper.text()).toContain('Pinia Store Counter')
    expect(wrapper.text()).toContain('Count: 0')
  })

  it('increments store counter when button clicked', async () => {
    const wrapper = mount(HomeView)
    const incrementButton = wrapper.findAll('button').find(b => b.text().includes('Increment'))
    await incrementButton?.trigger('click')
    expect(wrapper.text()).toContain('Count: 1')
  })
})