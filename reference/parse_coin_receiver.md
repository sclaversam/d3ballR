# Read the receiving team off a coin-toss row

Coin-toss wording varies by StatCrew format: "Carnegie Mellon wins toss
and defers; UC will receive; ...", "UWL wins toss will receive and
defends west", "Gettysburg wins toss, defers, CMU to receive and defend
west", "Carnegie Mellon to receive and defend the East end zone". The
receiver is the reference right before "will receive" / "to receive" (or
the toss winner, when the winner's own clause says it receives).

## Usage

``` r
parse_coin_receiver(text)
```

## Arguments

- text:

  Coin-toss row text.

## Value

The receiver reference as written (name or token), or NA.
