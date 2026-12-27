# Look like fzf: its tokyonight colors and no status bar
_: {
  programs.television = {
    # No background, so that the terminal's shows through as in fzf
    themes.fzf-tokyonight = {
      border_fg = "#27a1b9";
      text_fg = "#c0caf5";
      dimmed_text_fg = "#545c7e";
      # the prompt and the query
      input_text_fg = "#2ac3de";
      result_count_fg = "#545c7e";
      result_name_fg = "#c0caf5";
      result_line_number_fg = "#ff9e64";
      result_value_fg = "#c0caf5";
      selection_fg = "#c0caf5";
      selection_bg = "#283457";
      match_fg = "#2ac3de";
      preview_title_fg = "#ff9e64";
      channel_mode_fg = "#1a1b26";
      channel_mode_bg = "#faba4a";
      remote_control_mode_fg = "#1a1b26";
      remote_control_mode_bg = "#9ece6a";
      action_picker_mode_fg = "#1a1b26";
      action_picker_mode_bg = "#bb9af7";
    };

    settings.ui = {
      theme = "fzf-tokyonight";
      status_bar.hidden = true;
    };
  };
}
