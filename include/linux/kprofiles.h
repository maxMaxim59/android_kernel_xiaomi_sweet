/* SPDX-License-Identifier: GPL-2.0 */
/*
 * Kprofiles exported API prototypes.
 *
 * On 4.14 these were declared implicitly and the build tolerated
 * missing-prototypes; 6.18 builds with -Wmissing-prototypes as error,
 * so the exported symbols from drivers/misc/kprofiles/{main,game}.c
 * are declared here.
 */
#ifndef _LINUX_KPROFILES_H
#define _LINUX_KPROFILES_H

#include <linux/notifier.h>
#include <linux/types.h>

struct kobject;
struct task_struct;

void kp_set_mode_rollback(unsigned int level, unsigned int duration_ms);
void kp_set_mode(unsigned int level);
int kp_active_mode(void);
int kp_notifier_register_client(struct notifier_block *nb);
int kp_notifier_unregister_client(struct notifier_block *nb);
int kp_governor_register(void);
void kp_governor_unregister(void);
unsigned int kp_game_get_raw_mode(void);
void kp_game_restore_silent(unsigned int level);
void kp_game_apply_mode(unsigned int level);
void kp_game_notify_cgroup(struct task_struct *task, bool is_top_app);
void kp_game_on_screen_off(void);
int kp_game_init(struct kobject *kp_kobj);
void kp_game_exit(struct kobject *kp_kobj);

#endif /* _LINUX_KPROFILES_H */
