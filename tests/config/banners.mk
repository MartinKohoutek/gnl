###############################################################################
#                                   BANNERS                                   #
###############################################################################

define BANNER
$(C_CYAN)
╔═════════════════════════════════════════════════════════════════════════════╗
║                                                                             ║
║                           ██████╗  ███╗   ██╗ ██╗                           ║
║                          ██╔════╝  ████╗  ██║ ██║                           ║
║                          ██║  ███╗ ██╔██╗ ██║ ██║                           ║
║                          ██║   ██║ ██║╚██╗██║ ██║                           ║
║                          ╚██████╔╝ ██║ ╚████║ ███████╗                      ║
║                           ╚═════╝  ╚═╝  ╚═══╝ ╚══════╝                      ║
╠═════════════════════════════════════════════════════════════════════════════╣
║                            $(C_WHITE)Get Next Line Tester 1.0$(C_CYAN)                         ║
║                       $(C_GRAY)Created by mkohoute • 42 Prague 2026$(C_CYAN)                  ║
╚═════════════════════════════════════════════════════════════════════════════╝
$(C_RESET)
endef
export BANNER

define USAGE
$(C_CYAN)
╔═════════════════════════════════════════════════════════════════════════════╗
║                               Push_Swap Help                                ║
╠═════════════════════════════════════════════════════════════════════════════╣
║     $(C_CYAN)all$(C_RESET)\t\t- Build the executable $(NAME)$(C_CYAN)               	      ║
║     $(C_CYAN)bonus$(C_RESET)\t\t- Build the executable $(BONUS_NAME)$(C_CYAN)               	      ║
║     $(C_CYAN)clean$(C_RESET)\t\t- Clean up object and dependency files$(C_CYAN)                ║
║     $(C_CYAN)fclean$(C_RESET)\t\t- Clean up all build artifacts$(C_CYAN)                        ║
║     $(C_CYAN)re$(C_RESET)\t\t- Rebuild the entire project$(C_CYAN)                          ║
║     $(C_CYAN)debug$(C_RESET)\t\t- Rebuild $(NAME) with ASan + UBSan$(C_CYAN)                 ║
║     $(C_CYAN)cdebug$(C_RESET)\t\t- Rebuild $(BONUS_NAME) with ASan + UBSan$(C_CYAN)                   ║
║     $(C_CYAN)help$(C_RESET)\t\t- Show this help message$(C_CYAN)                              ║
╚═════════════════════════════════════════════════════════════════════════════╝
$(C_RESET)
endef
export USAGE
