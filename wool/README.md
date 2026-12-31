# The kernel of Wool

Linux 7.0 with the changes that [Wool](https://github.com/WoolHQ/Wool) needs to move a GPU between Linux and Windows, and with Ubuntu's kernel merged in.

`git log --first-parent v7.0..` lists only the commits of Wool and the merges.

## Build

You need Docker with buildx. The build takes about 15 minutes on 20 CPU threads, and about 40 GB where Docker keeps its data.

```
wool/build.sh
```

It builds the last commit and puts `wool-kernel_*_amd64.deb` into `wool/dist/`. To try the package with Wool, run `make kernel KERNEL=<the package>` in the folder of Wool.

## Merge a new Ubuntu kernel

Take a version that Ubuntu has released, not only tagged. Ubuntu's own build of it is needed for the comparison.

```
git fetch --no-tags https://git.launchpad.net/~ubuntu-kernel/ubuntu/+source/linux/+git/resolute tag Ubuntu-7.0.0-59.59
git merge Ubuntu-7.0.0-59.59
```

Then change `UBUNTU`, `RELEASE` and `SNAPSHOT` in [version](version).

## License

GPL-2.0, like Linux. See [COPYING](../COPYING).
