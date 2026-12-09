import { describe, expect, it } from 'vitest'
import { toolActivity } from './agent-tool-activity'

describe('toolActivity', () => {
  it.each([
    ['vertice__list_accounts', 'accounts'],
    ['list_accounts', 'accounts'],
    ['vertice__get_account_summary', 'accounts'],
    ['vertice__list_transactions', 'transactions'],
    ['vertice__list_asset_transactions', 'assets'],
    ['vertice__list_recurring_transactions', 'recurring'],
    ['vertice__get_recurring_subscriptions', 'recurring'],
    ['vertice__list_transfer_candidates', 'transfers'],
    ['vertice__get_budget_vs_actual', 'budgets'],
    ['vertice__list_group_settlements', 'groups'],
    ['vertice__get_cash_flow', 'reports'],
    ['vertice__get_net_worth', 'reports'],
    ['vertice__aggregate', 'reports'],
    ['vertice__search_all', 'search'],
    ['vertice__search_knowledge_base', 'knowledge'],
    ['vertice__propose_create_rule', 'proposal'],
    ['vertice__preview_rule', 'rules'],
  ])('%s reads as %s', (name, activity) => {
    expect(toolActivity(name)).toBe(activity)
  })

  it('never reads meaning into another server\'s tools', () => {
    expect(toolActivity('github__list_accounts')).toBe('other')
  })

  it('falls back to the generic activity for an unknown tool', () => {
    expect(toolActivity('vertice__something_new')).toBe('other')
  })
})
