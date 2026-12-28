// See-through windows. The ui library keeps a solid backing behind a titled window unless its
// glass is on, so a window opacity below 100% would only darken towards that backing.
#import <AppKit/AppKit.h>
#include <stdint.h>
#include <stdlib.h>
#include <sys/stat.h>
#include <sys/sysctl.h>

// Clears (on != 0) or restores the solid backing of every terminal window. `glass` says that the
// library's glass is on, which hides the backing itself. Returns how many windows were set.
// Main thread only; does nothing elsewhere or without windows.
uint64_t agent_terminal_clear_windows(uint64_t on, uint64_t glass) {
    if (![NSThread isMainThread] || !NSApp) return 0;
    uint64_t count = 0;
    Class metal = NSClassFromString(@"UiMetalView");
    for (NSWindow *win in NSApp.windows) {
        if (!(win.styleMask & NSWindowStyleMaskTitled) || !metal) continue;
        NSView *backing = nil;
        bool ours = false;
        for (NSView *v in win.contentView.subviews) {
            if ([v isKindOfClass:metal]) ours = true;
            else if ([v class] == [NSView class] && v.layer.opaque) backing = v;
        }
        if (!ours) continue;
        win.opaque = on ? NO : YES;
        win.backgroundColor = on ? NSColor.clearColor : NSColor.windowBackgroundColor;
        backing.hidden = on || glass;
        [win invalidateShadow];
        count++;
    }
    return count;
}

// The device number of the terminal behind the pseudo-terminal `fd`, or 0. Programs in a pane have
// it as their controlling terminal, which tells an agent's pane from the others.
uint64_t agent_terminal_tty_of_fd(int32_t fd) {
    char name[128];
    struct stat st;
    if (fd < 0 || ptsname_r(fd, name, sizeof name) != 0 || stat(name, &st) != 0) return 0;
    return (uint64_t)(uint32_t)st.st_rdev;
}

// The device number of the controlling terminal of process `pid`, or 0.
uint64_t agent_terminal_tty_of_pid(uint64_t pid) {
    if (pid == 0 || pid > INT32_MAX) return 0;
    int mib[4] = { CTL_KERN, KERN_PROC, KERN_PROC_PID, (int)pid };
    struct kinfo_proc info;
    size_t size = sizeof info;
    if (sysctl(mib, 4, &info, &size, NULL, 0) != 0 || size < sizeof info) return 0;
    dev_t dev = info.kp_eproc.e_tdev;
    return dev == NODEV ? 0 : (uint64_t)(uint32_t)dev;
}

// Lets the Dock icon jump once, unless the app is in front. Main thread only.
uint64_t agent_terminal_bounce(void) {
    if (![NSThread isMainThread] || !NSApp || NSApp.active) return 0;
    [NSApp requestUserAttention:NSInformationalRequest];
    return 1;
}
