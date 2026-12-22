# HoldQ: ideas, 22 December 2026

From the code and the past decisions only; no complaints were gathered for this app. Best first. "Draft" names the
branch. What bounds them: no settings, no permission, the same hold every time, few words.

1. **Keep holding to reopen** (draft/reopen). After the quit the same press, held on, opens the app again.
   - Helps: everyone who restarts an app (it misbehaves, a permission was given), and whoever held over the wrong app.
     A few times a week.
   - Cost: about 100 lines, one more sentence in the sign, seen only by those who hold on.
   - Could go wrong: a hand that lets go late sees the sign for a moment; an app that updates itself while quitting is
     opened in the middle of it.
2. **The sign says the app is busy** (draft/busy). In a call, an export, a film: "HandBrake is busy. Hold ⌘Q to quit".
   - Helps: whoever quits on purpose and forgot what runs behind the window. A few times a month, but costly each time.
   - Cost: about 50 lines, no new element.
   - Could go wrong: apps that always keep the Mac awake always read busy; work in a helper process is missed.
3. **Hold longer to force quit an app that hangs**, as the power button does: if the app is still there 4 s after the
   quit and the keys are still down, a second sign and ring, then a force quit.
   - Helps: everyone, about monthly; replaces the search for ⌥⌘Esc.
   - Cost: about 60 lines; shares the place of idea 1, so the two would be written as one.
   - Could go wrong: an app that is asking about unsaved work is also "still there". Only safe with a sign that names
     the loss and a ring longer than the first. An app that does not quit was left as macOS leaves it; what that does
     not answer is that a full ring says "quitting now", and here it is not so.
4. **⌘Q goes through to another computer.** While Screen Sharing or a virtual machine is in front, HoldQ lets the key
   go and takes it back after.
   - Helps: people who work on a second machine, daily; for them the app is in the way today.
   - Cost: about 40 lines and a list of apps inside the code.
   - Could go wrong: in those apps a slip then quits at once whenever they treat ⌘Q as their own. Turned down before,
     because a hot key can't be passed on and there are no settings; it can be given up while such an app is in front,
     with no setting. Needs a try with each app first.
5. **Hold ⌥⌘Q too** (Quit and Keep Windows): the same slip one key further, today with no protection.
   - Helps: few, rarely.
   - Cost: a second hot key. The quit HoldQ sends can't say "keep windows", so the meaning of ⌥⌘Q would be lost:
     not before a way to send it is found.
6. **The sign near the window, not in the middle of the screen**, on a large display.
   - Helps: people with wide screens, at every quit.
   - Cost: 15 lines; the place of a window can be read with no permission.
   - Could go wrong: the sign no longer stands in one place, which is part of why it is read without looking.
7. **Works with Sticky Keys**: with that macOS setting on, ⌘ is not held by hand, so the hold should count Q alone.
   - Helps: people who press one key at a time; for them it decides whether they can use the app.
   - Cost: small, but there is no public call that tells the setting; needs a look on a Mac.
8. **How many windows go**: "Hold ⌘Q to quit Safari, 7 windows".
   - Helps: whoever forgot windows on other Spaces.
   - Could go wrong: without a permission the count takes in windows an app keeps and never shows. A wrong number is
     worse than none.

Considered and left out:
- **Two quick presses quit at once.** It would save the second at every quit on purpose. But the slip HoldQ exists for
  is a finger one key off during ⌘W ⌘W ⌘W, and that presses ⌘Q twice as easily as once.
- **A shorter hold for an app with no open window.** Music plays and downloads run with none, and the same key would
  take a different time from one press to the next.
- **A hold over the desktop quits every app.** After a row of quits the desktop is what is left in front, so the next
  hold would land there by itself.
