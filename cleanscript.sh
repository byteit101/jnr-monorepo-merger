#!/bin/bash
set -e

JNR="$1"
dest=$JNR.new
if [ -d $dest ]; then
	rm -rf $dest
fi
cp $JNR $dest -r
cd $dest

# Check out all branches in origin
git for-each-ref --format='%(refname:short)' refs/remotes/origin/ | while read remote; do
	branch="${remote#origin/}"
	if [[ "$branch" != "master" && "$branch" != "main" && "$branch" != "origin" ]]; then
		git branch --track "$branch" "$remote"
	fi
done

# prefix tags and branches
git for-each-ref --format='%(refname:short)' refs/heads/ | while read branch; do
	if [[ "$branch" != "$JNR"* ]]; then
		git branch -m "$branch" "$JNR-$branch"
	fi
done

git for-each-ref --format='%(refname:short)' refs/tags/ | while read tag; do
	if [[ "$tag" != "$JNR"* ]]; then
		git tag "$JNR-$tag" "$tag" # Note, not deferencing now, test if this is ok
		git tag -d "$tag"
	fi
done

# Remove merged branches
git branch --merged | grep -vE "^\*|main|master|develop" | xargs --no-run-if-empty git branch -d

# trim origin
git remote rm origin

