# make -C v3-w2    copies the wrapper, ../rtl/boom_top.veryl, into rtl/,
#                  where its include picks up this config's core
#
# A copy, not a symbolic link: Veryl does not follow links when another
# project (a harness project) reads this one as a dependency.
rtl/boom_top.veryl: ../rtl/boom_top.veryl
	cp $< $@
