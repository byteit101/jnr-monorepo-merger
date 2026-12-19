#!/bin/bash
JNR="$1"
dest=$JNR.new
if [ -d $dest ]; then
	rm -rf $dest
fi
#mkdir $dest && git -C $dest init
cp $JNR $dest -r
cd $dest
#--source=./$JNR --target=$dest
../../git-filter-repo --filename-callback '
import unicodedata
try:
	if b"\\" in filename:
		print(b"slasher file")
	renorm = unicodedata.normalize("NFC", filename.decode("utf-8")).encode("utf-8")
	if renorm != filename:
		print(b"renormalized " + renorm)
	return renorm
except:
	print(b"PATH ERRROR on " + filename)
	return filename
' --commit-callback '
import re
global rewritten_marks
if "rewritten_marks" not in globals():
    rewritten_marks = set()

relink = any(p in rewritten_marks for p in commit.parents)

if not re.match(rb"^\d+ [+-]\d{4}$", commit.author_date):
    commit.author_date = commit.author_date.split(b"> ")[-1]
    relink = True
if not re.match(rb"^\d+ [+-]\d{4}$", commit.committer_date):
    commit.committer_date = commit.committer_date.split(b"> ")[-1]
    relink = True
if relink:
	rewritten_marks.add(commit.id)
	cleanmsg = commit.message.strip()
	suffix = b"\nOriginal-Git: https://github.com/jnr/'$JNR'/commit/" + commit.original_id + b"\n"
	multiline = b"\n" in cleanmsg
	has_tailers = multiline and b": " in cleanmsg.split(b"\n")[-1]
	if has_tailers:
		commit.message = cleanmsg + suffix
	else:
		commit.message = cleanmsg + b"\n" + suffix
' --refname-callback '
if b"refs/remotes/origin" in refname and refname != b"refs/remotes/origin/master":
	print(b"ORIGIN = " + refname)
	rdir,rpath = os.path.split(refname)
	if b"'$JNR'-" in rpath:
		return b"refs/heads/" + rpath
	else:
		return b"refs/heads/'$JNR'-" + rpath
#elif refname == b"refs/heads/master" or refname == b"refs/remotes/origin/master":
#	print(b"MASTER= " + refname)
#	return refname
elif b"refs/heads" in refname:
	#print(b"BRANCH= " + refname)
	rdir,rpath = os.path.split(refname)
	if b"'$JNR'-" in rpath:
		return refname
	else:
		return rdir + b"/'$JNR'-" + rpath
elif b"refs/tags" not in refname:
	print(refname)
	return refname
elif b"'$JNR'" not in refname:
	rdir,rpath = os.path.split(refname)
	return rdir + b"/'$JNR'-" + rpath
else:
	return refname
'
git checkout $JNR-master

git branch --merged | grep -vE "^\*|main|master|develop" | xargs --no-run-if-empty git branch -d

# can't remove refs
# source and target
# globals

# if b"refs/heads" in refname:
# 	rdir,rpath = os.path.split(refname)
# 	return rdir + b"refs/heads/'$JNR'-" + rpath
