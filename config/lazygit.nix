{ lib, host, ... }: {
    programs.lazygit = {
        enable = true;
        settings = {
            promptToReturnFromSubprocess = false;
            git = {
                diffRenderers = [
                    {
                        colorArg = "always";
                        command = "delta --line-numbers --paging=never";
                    }
                ];
                log = {
                    showWholeGraph = true;
                };
                localBranchSortOrder = "alphabetical";
                remoteBranchSortOrder = "alphabetical";
            };
            customCommands = [
                {
                    key = "x";
                    command = "tig --all";
                    context = "global";
                    output = "terminal";
                }
            ];
        };
    };
}
