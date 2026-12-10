# Collider - Home and Consensus views, and the settings popup

**Requirements, in the owner's own words.** Captured verbatim from the owner's message of 2026-12-10 to the Collider closeout session (mvs_49015331dd234e74ade0bb4f2da87830). Nothing below has been rewritten, reordered or reinterpreted - spelling, punctuation and spacing are the owner's.

- **Source:** owner's message of 2026-12-10 (Collider closeout session), the section on the Home and Consensus views and the settings popup.
- **Excerpt boundary:** from "all these Home and ticker viewers are moot" through the end of the settings description, "i think edge fade blur will work. but use your skills to figure out how to do this."
- **Out of scope of this document:** the paragraphs that follow in the same message (memex integration, model training and hiring, the 69 trees, rewards, and the premium theme market title) are different items and are not part of this document.
- **Photo:** the owner's attached photo 1 (Screenshot 2026-12-09 034904.png) is the settings photo he refers to in the text ("the attached photo only shows the size"). The image file travels with his message and is delivered alongside this document; it is not embedded here. His photos 2 and 3 belong to the premium theme market item, not to this one.
- **Tracked in:** Collider PRD 5.5, sheet Requirements, rows R99-R116. PRD rev 6 is untouched.

## His requirements, verbatim

```text
all these Home and ticker viewers are moot and behind rev. . ive come up with a better way to handle the Home and Consensus Views. 
First read those two voting layout docs. part 1 and 2. and implement that. then:
1. settings popup stays small, demure. but tabbed. Each view has a tab: General,home, consensus,  files, smart gen
2. Each tab contains the essential controls/toggles/settings applicable to that view as shown below:

General: include any 1-3 general applying settings. useful settings, not frivolous preferences. no "dark mode" toggle. 
Home: Models" button that pops open to an overview of similar styling to the app pane. and like the app overlay pane, it will only have a frosted backgrop to its immediate container. the rest of the screen is unaffected. instead of "SMART GEN, FILES, BROWSER, etc." it's the model names and their badges ( get the logos from online) and borderless cinematic tabs at bottom (or top) like thefigma reference the tabs are for model category. it's single select. it can also be opened from the Home/Conversations view in the side nav bar.. Like the conversations/history button (which opens up the conversation selector slide out pane, which is pinnable)  locked models should bevisually and effectively locked. getting a subscription should unlock them visuallly and effectively. Pro unlocks the pro models in image and video tab and smart genie(not pictured in this view. click on a model to toggle it off or on.locked model will have their entire row dimmed and chainlocked. toggled off models can recede and gray out. selected models can cinemaically float (ambient animation opprtunity, take it seriously or youre out) and of course light up. animate all activities. all movement. smooth and realistic. you know the drill. 
Models tab in settings will also have an autosave conversation history toggle and a smart gen uato generate toggle, with the requisite tooltip popup on first toggle. 
Consensus settings tab: Same model button to same models popup overlay selector (remember it only has the localized border fade. no removal of content in the back or blurring of it. it's a quick selector. a multi selector in fact. so thats a major difference between this view's consensus settings tab's model selector and Home's settings tab's model selector
And then instead of the auto save conversation history toggle, it's autosave consensus history toggles 

fill out the settings tab for the remaining views. 1-3 important ones each

3. opening settings via the icon in the nav bar at bottom will open up the settings menu to that view's screen. If youre in smart gen and you click settings, it opens up the smart gens tab in settings . you can still access other tabs from here. but focus is always on the current view's tab initially. 

visually, ssettings pane is demure and so are all of its tabs. all equal size, regardless of the amount of information displayed.  it should also resemble the jarvis (from iron man) hologram projection look, where it's embedded in the foreground for the user. like a projection. like mysterio's presentation of earth 626 and the elementals to spiderman in no way home.  the attached photo only shows the size. the content will be adjusted according to my description, and the visual design will also. and also, remember, these arent work surfaces. so the background ui processes will not be affected. only its edge fade blur or whatever oyu come up with will bring it to foreground. the background everything stays put.  same with all menus within it and throughout the app like context menus. 

i think edge fade blur will work. but use your skills to figure out how to do this.

```

### The attached photo

*(The owner's attached photo 1 is Screenshot 2026-12-09 034904.png - the settings pane. It is attached to the message and delivered alongside this document.)*

*The owner's own words for this photo: "the attached photo only shows the size. the content will be adjusted according to my description, and the visual design will also."*

## Where each requirement landed in PRD 5.5

| PRD row | Domain area | Requirement (his words, verbatim) |
|---|---|---|
| R99 | Home | all these Home and ticker viewers are moot and behind rev. . ive come up with a better way to handle the Home and Consensus Views.  First read those two voting layout docs. part 1 and 2. and implement that. |
| R100 | Settings | 1. settings popup stays small, demure. but tabbed. Each view has a tab: General,home, consensus,  files, smart gen |
| R101 | Settings | 2. Each tab contains the essential controls/toggles/settings applicable to that view as shown below: |
| R102 | Settings (General) | General: include any 1-3 general applying settings. useful settings, not frivolous preferences. no "dark mode" toggle. |
| R103 | Settings (Home) | Home: Models" button that pops open to an overview of similar styling to the app pane. and like the app overlay pane, it will only have a frosted backgrop to its immediate container. the rest of the screen is unaffected. |
| R104 | Settings (Home) | instead of "SMART GEN, FILES, BROWSER, etc." it's the model names and their badges ( get the logos from online) and borderless cinematic tabs at bottom (or top) like thefigma reference the tabs are for model category. |
| R105 | Settings (Home) | it's single select. it can also be opened from the Home/Conversations view in the side nav bar.. Like the conversations/history button (which opens up the conversation selector slide out pane, which is pinnable) |
| R106 | Settings (Home) | locked models should bevisually and effectively locked. getting a subscription should unlock them visuallly and effectively. Pro unlocks the pro models in image and video tab and smart genie(not pictured in this view. |
| R107 | Settings (Home) | click on a model to toggle it off or on.locked model will have their entire row dimmed and chainlocked. toggled off models can recede and gray out. selected models can cinemaically float (ambient animation opprtunity, take it seriously or youre out) and of course light up. animate all activities. all movement. smooth and realistic. you know the drill. |
| R108 | Settings (Home) | Models tab in settings will also have an autosave conversation history toggle and a smart gen uato generate toggle, with the requisite tooltip popup on first toggle. |
| R109 | Settings (Consensus) | Consensus settings tab: Same model button to same models popup overlay selector (remember it only has the localized border fade. no removal of content in the back or blurring of it. it's a quick selector. a multi selector in fact. so thats a major difference between this view's consensus settings tab's model selector and Home's settings tab's model selector |
| R110 | Settings (Consensus) | And then instead of the auto save conversation history toggle, it's autosave consensus history toggles |
| R111 | Settings (Files, Smart Gen) | fill out the settings tab for the remaining views. 1-3 important ones each |
| R112 | Settings | 3. opening settings via the icon in the nav bar at bottom will open up the settings menu to that view's screen. If youre in smart gen and you click settings, it opens up the smart gens tab in settings . you can still access other tabs from here. but focus is always on the current view's tab initially. |
| R113 | Settings | visually, ssettings pane is demure and so are all of its tabs. all equal size, regardless of the amount of information displayed.  it should also resemble the jarvis (from iron man) hologram projection look, where it's embedded in the foreground for the user. like a projection. |
| R114 | Settings | and also, remember, these arent work surfaces. so the background ui processes will not be affected. only its edge fade blur or whatever oyu come up with will bring it to foreground. the background everything stays put.  same with all menus within it and throughout the app like context menus. |
| R115 | Settings | i think edge fade blur will work. but use your skills to figure out how to do this. |
| R116 | Settings | like mysterio's presentation of earth 626 and the elementals to spiderman in no way home.  the attached photo only shows the size. the content will be adjusted according to my description, and the visual design will also. |

Verification and source columns for these rows are in the PRD sheet itself. PRD rev 6 was not touched.