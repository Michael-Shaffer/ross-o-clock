# Ross o'clock

```
                     .,;@@@@8@@@@&@@@@@@@@@@@@;,.
                 .;@@@@&@@@@@@@@@@@@8@@@@@@@&@@@@@@;.
             .;@@@@&@@@@@@@@@&@&&@&@@@@@@@@@@@@@@@@@88@;.
          .;@@@@@@@8@@@@@@@@@@@@@8@@@@@@@@@@@@@@@@@@@@8@@@;.
        ,@@@8@@@@@@@@@@@@@@@@@@@@@@&@&&@@@@@@@@@@@@@8@@@8&@@@,
       @@@@@@&@@@@@@@@@@@@@@@@@@@@@&@@@&@@@@@@@@@@@@@@@@@@@@@@@
      @@@@@@@@@&@@@@@@@@@&@@&@@@@@@@@@&@@@@@@@&@@@@@@@@@@@@@@@@@
     &@@@@&@@@@@@@@@@@8&@@@@8@@@@&@@@@@@@@@@@@@@&@@@@@@@@&@&@&@@&
     @@@@@@@@@8@@@&@@@@@@@@@@@@8@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@
    @@@@@8@@@@@@@@@@@@@@@@@@@@@@@@@8@@@@@@@@@@@8@@@@@@&@@@@@@@@@@@
    @@@@@@@@@@@@@8@@@@@@@@.--~~~~~~~~~~~~--.@@@@@@@@@@&8@@@@@@@@@@
    @@@@@&@8@@@8@@@@@@@@/'                  `\@@@@@@&@@@@@@@&@@@@@
    @@@@@@&@&@8@@@@@@@@/   _.--==-..-==--._   \@@@@@@@@@8@8@@@@@@@
    @@@@@@@@@@@@@@@@@@|  .'                `.  |@@@@@@@@@&@@@@@@@@
    @@@@@@@@@@@@@@@@@@|     .--.      .--.     |@@@@@@@@@@@8@@@@@@
     @@@@@@@@@8@@@@@@(|    ( () )    ( () )    |)@@@@@@&@@@@8@@@@
     @@@@@&@@@@@@@@@@ |     `--'      `--'     | &@@@@@@@@@@@@@@@
      @@@@@@@8@@@@@@@ |           ||           | &@@@@@@@8@@@@@&
       @@&@@@@@@@@@@@ |          (__)          | @@@@@8@@@@@@@@
        @@@@@@@@@@@@@ |%%     %%%%%%%%%%     %%| @&@@@@@@@@@@@
         @@&@@@8@8@@@ %%%%%%%%%%%%%%%%%%%%%%%%%% @@@@@@@@@@8@
          @@@@@@@@@@@ %%%%%%%  `.____.'  %%%%%%% @@@@@@@@@@@
            @@@@@@@@  %%%%%%%%%%%%%%%%%%%%%%%%%%  &@&@@@@@
              '@@@@@  `%%%%%%%%%%%%%%%%%%%%%%%%'  @@@&@`
                       `%%%%%%%%%%%%%%%%%%%%%%'
                         `%%%%%%%%%%%%%%%%%%'
                   ________`%%%%%%%%%%%%%%'________
              _.--'        \  `%%%%%%%%'  /        `--._
           .-'              \   `%%%%'   /              `-.
         .'                  \    `'    /                  `.

       "We don't make mistakes, just happy little accidents."
```

A small Windows bedtime script. Every night at 9:30 PM it closes your Steam
games and Discord and puts on Bob Ross instead.

## What it does

1. **9:25 PM:** a small always-on-top window starts a 5-minute countdown so you
   can save your game. It has three buttons:
   - **Ross now:** skip the countdown.
   - **Snooze 10 min:** one snooze per night.
   - **Skip tonight:** do nothing.

   Closing the window counts as "go."
2. **9:30 PM:** it closes every Steam game and Discord. It finds games by
   checking for anything running from a `steamapps\common` folder, in any Steam
   library. Each game gets 10 seconds to close normally before it is forced.
   The Steam client stays open.
3. It opens the official *Joy of Painting (Full Episodes)* playlist in your
   browser.

After that you're in control again; nothing keeps running in the background.

## Install

Requires Windows 10 or 11 with the built-in Windows PowerShell 5.1. Admin isn't
needed.

```powershell
powershell -ExecutionPolicy Bypass -File install.ps1              # daily at 9:25 PM
powershell -ExecutionPolicy Bypass -File install.ps1 -At '10:00 PM'
powershell -ExecutionPolicy Bypass -File install.ps1 -Uninstall
```

The installer copies the script to `%LOCALAPPDATA%\RossOClock` and registers
a scheduled task named **Ross o'clock**. It runs only while you're logged in
and doesn't catch up on runs missed while the PC was off.

Run the installer from a normal terminal. If you run it from inside a packaged
app (Microsoft Store and MSIX apps), Windows writes the copy into that app's
private folder and the scheduled task can't find it.

## Try it

```powershell
powershell -ExecutionPolicy Bypass -File ross-o-clock.ps1 -WarnSeconds 15 -DryRun
```

A dry run shows the countdown, lists what it would have closed and opens Bob
Ross, but closes nothing.

## Settings

The video URL, the Discord process names, the snooze length and the number of
snoozes are at the top of [`ross-o-clock.ps1`](ross-o-clock.ps1). After
editing, run `install.ps1` again so the scheduled task picks up the change.

Unsaved game progress is lost when a game is closed. That's what the
countdown is for.
