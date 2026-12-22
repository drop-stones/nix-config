{ claude-plugins-official, mattpocock-skills, ... }:
let
  mattpocock = "${mattpocock-skills}/skills";
in
{
  programs.claude-code = {
    # /revise-claude-md and the claude-md-improver skill
    plugins.claude-md-management = "${claude-plugins-official}/plugins/claude-md-management";

    skills = {
      # /grill-me delegates to the grilling skill, so both are required
      grilling = "${mattpocock}/productivity/grilling";
      grill-me = "${mattpocock}/productivity/grill-me";
      handoff = "${mattpocock}/productivity/handoff";
      teach = "${mattpocock}/productivity/teach";
      diagnosing-bugs = "${mattpocock}/engineering/diagnosing-bugs";
    };
  };
}
