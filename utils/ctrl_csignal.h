#ifdef __cplusplus
extern "C" {
#endif

#include <signal.h>

volatile bool    got_ctrl_c;
struct sigaction main_sa;

void ctrl_csignal_register(void (*func)(int)) {
	got_ctrl_c         = false;
	main_sa.sa_handler = func;
	main_sa.sa_flags   = 0;

	sigemptyset((sigset_t *) &(main_sa.sa_mask));
	sigaction(SIGINT, (struct sigaction *) (&main_sa), nullptr);
}

bool gotctrl_csignal(void) {
	if (got_ctrl_c) {
		got_ctrl_c = false;
		return true;
	}
	return false;
}

void ctrl_csignal_handler(int signal) {
	if (signal == SIGINT) {
		got_ctrl_c = true;
	}
}

#ifdef __cplusplus
}
#endif
