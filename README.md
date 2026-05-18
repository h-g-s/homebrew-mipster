# homebrew-mipster

[Homebrew](https://brew.sh) tap for [MIPster](https://github.com/h-g-s/mipster) — an open-source Mixed Integer Programming (MIP) solver.

## Install

```sh
brew tap h-g-s/mipster
brew install --HEAD mipster   # build from source (until first release)
```

Once versioned releases are published:

```sh
brew install mipster           # installs pre-built bottle
```

## Usage

```sh
mipster problem.mps -solve
mipster --help
man mipster
```

The parameters reference PDF is installed at:

```
$(brew --prefix)/share/doc/mipster/mipster-parameters.pdf
```

## Update

```sh
brew upgrade mipster
```

## Uninstall

```sh
brew uninstall mipster
brew untap h-g-s/mipster
```
