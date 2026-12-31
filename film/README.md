# The launch film

34 seconds, every pixel and every sound made in code with [Bloodshot](https://github.com/anomalyco/bloodshot).
The numbers it shows were measured with a real Joy-Con.

```sh
git clone https://github.com/anomalyco/bloodshot && cd bloodshot
./scripts/bloodshot setup
cp ../joycon-mouse/film/joycon.blood src/examples/flagship/
./scripts/bloodshot build joycon
BLOODSHOT_SPP=16 BLOODSHOT_DENOISE=oidn ./target/joycon -o joycon.mp4 --no-verify
```

Bloodshot's `verify` complains about it: things pop in and out on the beat, and that is the style.
The tall letters are Anton (SIL Open Font License), which comes with Bloodshot.
