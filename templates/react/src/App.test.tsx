import { render, screen, fireEvent } from '@testing-library/react'
import { describe, it, expect } from 'vitest'
import App from './App'

/**
 * The label and the value are sibling text nodes inside the same <p>
 * ("Count: " + {count}), so no single element owns the string "Count: 0".
 * Match on exact textContent of the paragraph instead of relaxing the
 * assertion -- a regex would also match every ancestor element.
 */
const showsCount = (n: number) => (_content: string | null, el: Element | null) =>
  el?.textContent === `Count: ${n}`

describe('App', () => {
  it('renders the counter with initial value 0', () => {
    render(<App />)
    expect(screen.getByText(showsCount(0))).toBeInTheDocument()
  })

  it('increments count when button is clicked', () => {
    render(<App />)
    const incrementButton = screen.getByRole('button', { name: /increment/i })

    fireEvent.click(incrementButton)
    expect(screen.getByText(showsCount(1))).toBeInTheDocument()

    fireEvent.click(incrementButton)
    expect(screen.getByText(showsCount(2))).toBeInTheDocument()
  })

  it('resets count when reset button is clicked', () => {
    render(<App />)
    const incrementButton = screen.getByRole('button', { name: /increment/i })
    const resetButton = screen.getByRole('button', { name: /reset/i })

    fireEvent.click(incrementButton)
    fireEvent.click(incrementButton)
    expect(screen.getByText(showsCount(2))).toBeInTheDocument()

    fireEvent.click(resetButton)
    expect(screen.getByText(showsCount(0))).toBeInTheDocument()
  })
})