# The kernel of Wool

Linux 7.0 with the changes that [Wool](https://github.com/WoolHQ/Wool) needs to move a GPU between Linux and Windows, and with Ubuntu's kernel merged in.

`git log --first-parent v7.0..` lists only the commits of Wool and the merges.

## Build

You need Docker with buildx. The build takes about 15 minutes on 20 CPU threads, and about 40 GB where Docker keeps its data.

```
wool/build.sh
```

It builds the last commit and puts `wool-kernel_*_amd64.deb` into `wool/dist/`. To try the package with Wool, run `make kernel KERNEL=<the package>` in the folder of Wool.

## New Ubuntu kernels

GitHub checks every day if Ubuntu has released a new kernel. If it has, the [Update](../.github/workflows/update.yml) workflow merges it and opens a pull request, and [Build](../.github/workflows/build.yml) puts the package into a draft release, which takes about two hours. Install that package and run `win` and `lin`. Merging the pull request then publishes the same package. Use a merge commit, because a squash loses the history that the next merge needs.

Update fails if the merge has a conflict. In that case, merge on your computer:

```
git switch -c ubuntu-7.0.0-59.59
wool/merge-ubuntu.sh 7.0.0-59.59
```

Fix and commit the conflict, then run the script again so that it changes [version](version). Push the branch and the tag `Ubuntu-7.0.0-59.59`, run Build on the branch, and open the pull request.

## License

GPL-2.0, like Linux. See [COPYING](../COPYING).
