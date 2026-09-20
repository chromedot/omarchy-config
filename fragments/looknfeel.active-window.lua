-- Make the active window easier to spot: thicker, brighter border and
-- dimmed inactive windows. Note: the color here overrides every theme's
-- border color; delete the `col` block to go back to theme colors.
hl.config({
  general = {
    border_size = 4,
    col = {
      active_border = { colors = { "rgba(ff8c00ff)", "rgba(ffd000ff)" }, angle = 45 },
    },
  },
  decoration = {
    dim_inactive = true,
    dim_strength = 0.2,
  },
})
