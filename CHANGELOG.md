# What's new

## 0.11.0

- **Settings, redrawn.** No more stacks of cards and rows of pill
  buttons: every tab is a calm list, with labels on the left, values on
  the right and thin lines between. Each choice opens a small menu, only
  Done is filled, and the tabs spread across the top. The Look tab shows
  what you're wearing, then Ready-made look, Style and Colors as slim
  picture dropdowns that fit any number of choices. Picking a style no
  longer folds the section away.
- **Charts along the bottom.** On wide CPU, GPU, Memory and Storage tiles
  in Bento, Plasma, Flat, Brutal and Pixel, the chart runs along the
  whole bottom instead of sitting in a corner.
- **More to read.** Power & fans shows today's peak and the last minute
  of power. Network shows how much you've downloaded and uploaded today.
  Both survive a restart and start over at midnight.
- **Readouts that line up.** Bento's details are plain rows like every
  other style's. Colors go on values only (a temperature's heat, Storage's
  read and write in their lines' colors), so every label starts at the
  same edge.
- **Bento, plainer.** Dark colors no longer tint cards a muddy brown, and
  all cards are the same color; the clock's weather sits on a lighter
  shade of its card.
- **Empty states that help.** An empty note offers a few ways to start.
  When nothing's playing, Now playing shows the last song and can bring
  an open player back to the front.

## 0.10.7

- **Now playing finds your song.** After a browser tab stops playing, the
  browser can leave an empty player behind, and the tile used to go blank
  even with Spotify paused on a song. It now shows whatever is playing,
  or else a song that's paused.
- **Tests on Arch** run again: the check updates the system before adding
  Python.

## 0.10.6

- **Bluetooth, redrawn to match the board.** Each device is a readout row
  ("Headset ···· 72%") over a battery bar drawn like the look's
  temperature bars, and a single device's charge is shown in big figures,
  like Temperatures. Many devices fit: rows shrink, a wide tile adds a
  second column only when it needs one, and past that the last row says
  "+2 more". Nothing connected, or Bluetooth off, shows a quiet Bluetooth
  mark.
- **Bluetooth settings.** In Settings → Personal: show device names or just
  their kind, one color or a rainbow or colors by charge, when to warn
  about a low battery (the device turns red and the tile glows), and your
  own title.
- **Readouts fit.** In Instrument Panel, a long label gives way to its
  value instead of running past the tile's edge.

## 0.10.5

- **A calmer Soft Bento.** Cards are colored by what they're for: one tint
  for your day (clock, Now playing), one for your notes and quotes, and
  system readings on the plain card. Power & fans fills with color only
  when it draws a lot.
- **One shape, one size.** In Bento, CPU, GPU, Memory and Storage all show
  a big number over a bar. In every look, titles and main numbers are the
  same size from tile to tile, and the number sits at the top.
- **Charts and cores in Bento.** History is a smooth line with a dot on
  the newest reading. Each core fills from the bottom with its load.
- **Cleaner rings.** A low reading is a short, even arc in one color, not
  a two-colored blob.
- **Flat's Now playing** is an ordinary card, not an inverted slab.
- **The clock's weather fits.** "Thunderstorm" and "Feels 30°" no longer
  get cut off beside the clock, and Bento's weather card keeps its icon
  and matches the clock card.
- **Retro Terminal's** titles and note hint fit their tiles.

## 0.10.4

- **Now playing, Instrument Panel style.** It reads like the rest of the
  panel: left-aligned, the output as a readout ("Headphones ···· 40%"),
  the time beside the play key, and the position as a tick scale with a
  needle. Play is an ordinary key, not a loud colored block.
- **Whole titles on the wide tile.** In Instrument Panel, the two-wide Now
  playing sizes its text for its column, like the tiles beside it, and
  wraps a long title instead of cutting it off.
- **No dead buttons.** Previous and next are left out when the player
  can't skip (a browser tab, often), in every style.
- **No empty band on small tiles.** Without room for a cover, the title
  starts at the top (on two lines when it fits) and the buttons stay at
  the bottom, with space between them and the progress bar.

## 0.10.3

- **Clocks that match the board.** Soft Bento's clock is an ordinary card
  again (with its colored weather card), not a bright slab on a dark
  board. Clear's clock, right on the wallpaper, is white with a shadow, so
  it reads on dark wallpapers too.
- **Readable text on colored cards.** Filled cards (Bento's Power, Brutal's
  clock, the weather card) pick black or white by real contrast: no more
  white on yellow.
- **Weather card words fit.** "Thunderstorm" shrinks a little instead of
  breaking mid-word and running off the card.
- **A calmer Temperatures tile.** Its big number is the board's color and
  size, and turns heat-colored only once it's warm. In Instrument Panel its
  rows are readouts like the other tiles'. The last bar no longer touches
  the bottom edge.
- **Clearer Clear panes** in light colors: more solid, so dark wallpapers
  don't turn them grey.
- **Release notes in Settings.** "What's new" shows what changed right
  there, not just a link to GitHub, and "Later" hides the notice until the
  next version (General → Updates brings it back).

## 0.10.2

- **Chips fit their tile.** In Soft Bento, a narrow Storage (or CPU, GPU,
  Memory) tile wraps its chips onto two lines; the dial now makes room
  for them instead of pushing the last chip past the card's edge.

## 0.10.1

- **No more cut-off readouts.** In Instrument Panel, long values such as
  the GPU's memory ("707 MiB / 8 GiB") showed as "… MiB / 8 GiB". The
  dotted leader now gives way first, then the label.
- **New screenshots** of the redesigned looks on the website and store page.

## 0.10.0

- **Three new styles.** *Neon* (dark panes outlined in glowing light),
  *Soft* (raised cards lit from the top left, like clay) and *Brutal*
  (thick ink borders, hard shadows, loud color blocks).
- **Eight new colors.** Light: Peach Sorbet, Sky Paper, Matcha, Lavender
  Mist. Dark: Nightfall, Espresso, Sakura Night, Neon Arcade.
- **Six new looks.** Neon Nights, Clay, Poster Pop, Night Owl, Café and Hanami.
- **Fine-tune any style.** Settings → Look → Mix your own → Fine-tune: the
  corners, the card (solid, frosted, see-through), the shadow and how bold
  the numbers are. Bento with square, solid cards is now one click away.
- **Sorted light to dark.** Colors and looks go from the lightest to the
  darkest, Follow Plasma placed by your own system colors, with an All /
  Light / Dark filter. The looks fit on one screen again.
- **Calmer Soft Bento.** Lighter numbers and titles; every detail chip
  keeps its label ("In use 5.3 GiB", not a bare "5.3 GiB").
- **Bento's weather card** stacks its icon, temperature and words, so
  "Partly cloudy" fits, and picks readable text on any color.

## 0.9.0

- **Every look redesigned, tile by tile.** Each style now lays its tiles
  out its own way, not just in its own colors:
  - *Plasma*: Breeze icons in tile titles, numbers over bars, filled charts.
  - *Glass*: Now playing over its own blurred album art, gradient clock digits.
  - *Flat*: a thick rule on each card, big bold numbers, square bars and
    columns, Now playing inverted.
  - *Clear*: the clock sits right on your wallpaper, hairline dials.
  - *Pixel*: health bars, Memory as inventory slots, pixel thermometers,
    pixel-art album covers.
- **Two new looks.** *Instrument Panel* (hairline panels, JetBrains Mono
  readouts, tick-mark dials) and *Soft Bento* (pastel cards, big Manrope
  numbers, chips, an ink clock with its own weather card).
- **Memory shows its cache** as a faint second part of the dial or bar.
- **A shorter Look tab.** Ready-made looks as thumbnails that draw each
  style for real, the style and colors under *Mix your own*, colors
  filtered by dark or light, and a *Surprise me* button.
- **Tile titles stay one size**, so a big tile's title no longer shouts.
- **Audio output on Now playing.** The speakers or headphones in use and
  their volume: scroll to change it, click the icon to mute.
- **Update check.** Once a day Solidget asks GitHub for the latest version
  number and tells you in Settings (and on the Settings button) when a new
  one is out. Nothing is downloaded. Turn it off in Settings → General.

## 0.8.1

- **Midnight and Snow in Glass.** Solid themes now keep their own clean
  card color in every style: no color glows, and their own edge line in
  Glass and Clear. Before, Glass + Midnight looked much like Aurora.
- **Lighter ring glow.** The halo and bright tip on the gauges are softer.
- **Two details on small gauges.** In a small square, CPU, GPU, Memory and
  Storage show a second line under the ring (temperature, available
  memory, writes) instead of empty space.

## 0.8.0

- **System health tile.** One score out of 100 for how your PC is doing,
  with the reasons: drive self-checks and wear, free space, heat, memory,
  services that failed, pending updates and a restart waiting for a new
  kernel. Nothing goes online: updates come from PackageKit's own list.
- **Bluetooth tile.** Your connected devices with their battery levels,
  turning red when one runs low. With personal info hidden it says
  "Headphones" or "Mouse" instead of the device's name.
- **Wi-Fi signal.** The Network tile shows signal bars under "Wi-Fi".
- **12- or 24-hour clocks** (#1). Settings → General → Units → Clocks:
  Auto follows your region. Also fixes 12-hour regions showing "23:11 PM":
  the clock, world clocks, sunrise and sunset and the Uptime tile now all
  show proper 12-hour time.
- **Hide the Settings button.** Settings → General → Settings button turns
  off the button that appears on hover; right-click opens Settings.
- **One Configure entry.** The right-click menu listed "Configure Solidget…"
  twice; now there's one, and it opens Solidget's Settings.
- **Calmer temperatures.** The Temperatures tile shows a running average,
  so the numbers and bars stop twitching every second.

## 0.7.3

- **Smoother temperatures.** The Temperatures tile's bars now ease to each
  new reading, colour and all, instead of jumping every second.

## 0.7.2

- **Fetch, for real.** The pet's toy now moves on its own: it flies,
  bounces lower each time, rolls to a stop and comes off the walls. Play
  throws it in from the front; the pet watches it, runs it down, carries it
  back in its mouth and begs for another throw, a few rounds over, with a
  lap of the room, a good shake or a toss of its own now and then.
  Afterwards it's too wound up to nap for a while, and goes back to the toy
  left lying about. On its own it takes a toy from the basket and plays.
- **A livelier pet.** New poses (lying about awake, scratching an itch,
  rolling on its back, barking) and routines: sniffing around the room,
  barking out of the window, a roll on the rug, coming over to say hi, the
  zoomies, chasing its tail. It comes over when your mouse does.
- **Naps when it's tired**, not every few minutes: energy runs down while
  it's awake (faster at night) and a nap fills it back up.
- **Its own bed.** In the den it naps on its own floor cushion, not the
  people's bed; and the den's bed (a single on narrow tiles) shows at every
  tile size.
- **Bowls always full.** It has a drink or a snack when it likes (with
  needs on, a snack counts as a meal).
- **Feed gives a treat**: a biscuit, jerky, cheese or a fish, dropped from
  your hand and caught in the air, sometimes after a trick.

## 0.7.1

- **RGB theme** is calmer: a thin rim on every tile, cut from one rainbow
  laid over the whole board, flowing slowly from top to bottom at a slight
  angle. No more glow or moving parts, and it no longer redraws the
  desktop ten times a second.
- The widget no longer runs off the bottom of the screen: if it's bigger
  than its screen (the desktop's layout area can be larger than the screen
  after scaling or rotation changes), it trims itself to fit, and the
  placements measure the real screen. A board arranged by hand with more
  rows than fit also shrinks its rows to fit.
- The palm tree's fronds (and the edges of some other pictures, like the
  pines, bush and hydrant) are no longer cut off.

## 0.7.0

- **New Uptime tile.** How long your PC has been on, over a scene you pick:
  the sky outside right now (sunrise, a blue day, sunset, stars and the
  real moon phase, with clouds, rain or snow from the weather), a watch
  dial of 60 ticks around the tile's edge with a sweep going round once a
  minute, a binary clock with 0s and 1s raining behind it (and the uptime
  in hex), a terminal running `uptime -p`, a heart monitor that sweeps across
  drawing beats that race with the CPU, a face that gets sleepier the longer you stay
  up, planets that go round once a minute, hour, day and week, drifting
  colors, your own picture, or just the numbers. Pick the font, weight,
  size, color, position, title and format (3d 2h, words, a ticking
  74:12:05 or days). It can show your longest uptime too (off by default). Click the tile to
  try the next scene. Binary is the default. Settings → Personal.
- **The desk pet has a home:** a room in perspective that fills the whole
  tile, with furniture standing against the back wall and a big window
  that shows the real sky and weather. Two rooms (Settings → Personal →
  Room): the cozy room (warm wallpaper, a honey floor, a bookshelf and
  plant, an armchair and lamp, a picture and a clock, the dog's own bed,
  hills and a cottage outside) and the nerd room (below). No header or
  caption; a thought bubble shows what the pet wants. It roams the whole
  floor (back and front, not just side to side), looks where it's going,
  naps in its bed, drinks and picks toys, and walks up to its bowl to eat.
  The room turns a little golden at sunrise and sunset and dimmer at night.
- **Look after it.** Buttons on the tile pet it, feed it, give it a bath,
  clean up after it, take it for a walk and play with it (or click the
  pet to pet it). It gets hungry, bored and grubby over hours, and needs
  to go out: skip walks and there's a mess to clean up. Time only counts
  while it's on screen. Don't want that? Turn "Needs looking after" off.
- **Walks** go through three places in a row: the park, a meadow by a
  pond, the woods, a snowy field, a frozen pond, snowy pines, the beach or
  desert dunes. The pet sniffs around, finds a tree or hydrant to pee on,
  and chases a bird, butterfly, squirrel, bunny, crab or a doggy friend.
- Pet settings moved to Settings → Personal: name, size, where walks go,
  when to show the buttons, needs on or off, and the room on or off.
- **Nerd room** (the default): a dark den with an LED strip, a bed with a
  tufted headboard and shelves above it, a desk with two monitors and a
  gaming chair, a rug, and a window onto a city that follows
  the real time and weather (lit windows, neon signs and a flying car after
  dark; clouds, rain or snow). The pet naps on the bed and leaves for walks
  through the door in the side wall.
- **Three new themes:** Snow (a true light theme: solid white tiles, dark
  text, vivid colors), Midnight (a true dark theme: solid near-black tiles with a fine edge) and RGB
  (black tiles with a rainbow rim: one rainbow laid across the whole board
  that flows from tile to tile, like an RGB keyboard). Ready-made looks for each: Daylight, Midnight and
  RGB Rig.
- In the Plasma style, tiles fill their space like in the other styles:
  the frame's shadow sits outside the tile instead of shrinking the card,
  and text gets proper padding from the card's edge.
- **Separate units:** pick °C or °F for the weather and for the PC's
  temperatures on their own (Settings → General → Units).
- The edit toolbar (with Done) is now at the top, where the Settings
  button is, so a taskbar along the bottom can't hide it. It and Settings
  stay on the visible part of the screen, even when the widget is taller
  than the screen (for example after changing display scaling). Thanks to a Bazzite user for the report.
- **Power & fans on laptops:** shows whether the charger is plugged in and
  how fast the battery charges or drains, and time until full or empty.
  The Battery tile shows the charger and time left too. Both update every
  10 seconds (was every minute), so plugging in shows up right away.

## 0.6.0

- **New Plasma style, now the default.** Tiles use your Plasma Style's own
  widget background, your accent color and plain headings, so the board
  sits in with Plasma's built-in widgets. Busy and hot readings use
  Plasma's green, yellow and red. Boards that already picked a style or
  theme keep it; Glass, Flat, Clear, Pixel and every theme are still in
  Settings → Look.
- In the Plasma style, Settings uses Plasma's own buttons, switches, text
  fields and tabs, on a Plasma dialog background. Media and focus timer
  buttons are flat like Plasma's, and every tile has the same padding.
- The right-click menu says **Configure Solidget…**, like other widgets.
- Now playing no longer pushes the song title and time past the tile's
  edge on wide, short tiles; the cover shrinks to make room.
- The Temperatures tile no longer pushes its last bar (SSD) past the
  bottom edge when it's short.
- Small video thumbnails from browsers (Chrome sends tiny ones) are no
  longer stretched and blurry in Now playing. They show whole, over a
  soft blurred copy of themselves.

## 0.5.0

- **Follow Plasma** now really follows Plasma: your system's background,
  text and accent color. Before, it looked just like Aurora.
- Aurora is now the default theme, so new boards look the same as before.
- Fixed the Follow Plasma card in Settings showing white text on a light
  background.
- **New desk pet:** an apricot teddy-cut poodle with round bear ears and
  short legs. It keeps busy: sits, wiggles, sniffs around, yawns,
  play-bows, trots and takes short naps. When the PC gets busy it hops,
  plays fetch, spins and does zoomies; when it's hot it lies down panting.
  The cat is still there: Settings → General → Desk pet.
- **Redesigned Now playing:** the cover fills the tile's height, the song
  name drops the repeated artist ("Artist - Song"), calmer buttons with the
  time beside them, and a thin progress line. Video thumbnails lose their
  black bars. Nothing spills out of small tiles anymore.
- Photo of the day captions are a sensible size on big tiles.
- **Top apps shows memory and CPU** for every app. Click "by CPU" in its
  corner to sort by memory instead.
- The Temperatures tile no longer cuts off its last bar when it's small.
- Theme and look cards keep the same size when you pick one.
- **Storage shows a read/write chart** like Network, with colored dots
  that match the lines.
- Fans spin smoothly again (a little more CPU than the one-step-a-second
  turn).

## 0.4.0

- **Works on more distros and hardware.** The hardware check is tested on
  Arch, Debian, Ubuntu, Fedora and openSUSE, plus simulated Raspberry Pi and
  Intel + NVIDIA laptop setups.
- **System check** in Settings → General: shows what's missing and the
  exact command to install it.
- Laptops with two GPUs show the dedicated one, the hotter temperature
  and the total power.
- Graphics without its own memory shows "Shared" instead of "0 B".
- Better names when `lspci` isn't installed; no build numbers after
  Arch or Tumbleweed.
- Focus timer alerts work even without `notify-send`.

## 0.3.0

The first public release.

- **20 tiles.** System stats (CPU, GPU, memory, temperatures, network,
  storage, fans, top apps, core heatmap, battery) and everyday ones (clock and
  weather, calendar, music controls, photo of the day, world clocks, focus
  timer, sticky note, quote of the day, and a pixel cat that reacts to your CPU).
- **4 styles × 10 color themes**, plus one-click looks like *Retro Terminal*.
- **Fits any space**, landscape or portrait. Drag and resize tiles; they stay
  where you put them.
- **Private by default**: computer name, Wi-Fi name, IP and location are hidden.
- **Light**: about 5% of one CPU core with every tile on.
- **Safe**: text from the internet is never treated as code or HTML, and
  every command the widget runs is checked.
