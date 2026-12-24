# Skills and plugins from flake inputs
{ inputs, ... }:
let
  mattpocock = "${inputs.mattpocock-skills}/skills";
in
{
  flake-file.inputs = {
    claude-plugins-official = {
      url = "github:anthropics/claude-plugins-official";
      flake = false;
    };
    mattpocock-skills = {
      url = "github:mattpocock/skills";
      flake = false;
    };
  };

  den.aspects.claude-code.homeManager.programs.claude-code = {
    # /revise-claude-md and the claude-md-improver skill
    plugins.claude-md-management = "${inputs.claude-plugins-official}/plugins/claude-md-management";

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
