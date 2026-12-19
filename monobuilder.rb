Includes = %w{posix unixsocket enxio constants ffi jffi parent}
Maybe = %w{process x86asm a64asm netdb signal release}
Excludes = %w{ffi-examples invoke jnr.github.io enxio-protocolfamily udis86}
# Retire Invoke and protocolfamily
# signal is mature, unixsocket has a surprising number of releases
# process has regular releases too
# x86asm and a64asm are also mature, no real changes since 2012/2018 respectively
Entry = "release"

Prefixes = {
	"posix" => "jnr-",
	"unixsocket" => "jnr-",
	"enxio" => "jnr-",
	"constants" => "jnr-",
	"ffi" => "jnr-",
	"jffi" => "",
	"parent" => "",
	"process" => "jnr-",
	"x86asm" => "jnr-",
	"a64asm" => "jnr-",
	"netdb" => "jnr-",
	"signal" => "jnr-",
	"release" => "",
	"ffi-examples" => "jnr-",
	"invoke" => "jnr-",
	"jnr.github.io" => "",
	"enxio-protocolfamily" => "jnr-",
	"udis86" => "jnr-"
}

RemovedTags = {
	"ffi" => %w[v2.0.9 2.0.9 2.3.4],
	"unixsocket" => %w[0.38.22],
}
RemovedBranches = {
	"ffi" => %w[branches/v1 update_jffi],
	"jffi" => %w[0.6.0_branch],
	"netdb" => %w[jnr-netdb-1_0],
}

Bads = %w{jffi ffi constants posix}

require 'fileutils'
require 'open3'

ENV["GIT_TERMINAL_PROMPT"] = "0" # supress auth requests for invalid uris


def systemnoi(*args)
	Open3.popen2e(*args) do |stdin, stdout, status_thread|
		stdin.close
		status_thread.join
		return status_thread.value.success?
	end
end

def clone(repo)

	FileUtils.mkdir_p("draft-core")
	Dir.chdir("draft-core") do
		type = nil
		if systemnoi("git", "clone", "https://github.com/jnr/jnr-#{repo}")
			type = "jnr-"
		elsif systemnoi("git", "clone", "https://github.com/jnr/#{repo}")
			type = ""
		else
			raise "Invalid URL #{repo}"
		end
		puts "#{repo.inspect} => #{type.inspect}"
	end
end

def clone_clean(repo)
	path = Prefixes[repo] + repo
	Dir.chdir(File.join("draft-core", path)) do
		tags = RemovedTags[repo] || []
		branchs = RemovedBranches[repo] || []
		tags.each do |tag|
			out, err, status =  Open3.capture3("git", "tag", "-d", tag)
			unless status.success?
				puts out
				puts err
				raise "Error cleaning #{repo}"
			end
		end
		branchs.each do |branch|
			out, err, status =  Open3.capture3("git", "branch", "-d", "-r", "origin/#{branch}")
			unless status.success?
				puts out
				puts err
				raise "Error cleaning #{repo}"
			end
		end
	end
end

def parse_bad(output)
	output.each_line.map do |ln|
		hash = ln.match(/error in commit (.*): badDate: invalid author\/committer line - bad date/)[1]
		raise "Something else" unless hash
		hash
	end
end

# find bad repos
def fsck repo
	path = Prefixes[repo] + repo
	Dir.chdir(File.join("draft-core", path)) do
		out, err, status =  Open3.capture3("git", "fsck")
		if status.exitstatus == 4
			puts "bad repo: #{path}"
			File.write("../#{repo}.bads", err)
		end
	end
end



def parse_broken(line)
	match = line.match(/^(author|committer) ([^"]+) <"([^"]+)"> (\d+ [+-]\d\d\d\d)$/)
	raise "invalid" unless match
	raise "invaild" unless match[2] == match[3] && match[2].length > 5
	return "#{match[3]} #{match[4]}"
end

# ensure the bad commits are only in one format
def back_check
	Bads.each do |repo|
		path = Prefixes[repo] + repo
		Dir.chdir(File.join("draft-core", path)) do
			bads = parse_bad File.read("../#{repo}.bads")
			bads.each do |bad|
				out, _ = Open3.capture2("git", "cat-file", "-p", bad)
				alns = out.each_line.find{|x|x.start_with? "author "}
				parse_broken(alns)
				cmts = out.each_line.find{|x|x.start_with? "committer "}
				parse_broken(cmts)
				#puts cmts
			end
		end
	end
end

def rewrite_bad(repo)
	puts ""
	puts "===== Rewriting bad repo #{repo} ===="
	path = Prefixes[repo] + repo
	Dir.chdir("draft-core") do
		system("../testscript.sh", path) or raise "script error"
	end
end

def rewrite_good(repo)
	puts ""
	puts " === Rewriting good repo #{repo} ===="
	path = Prefixes[repo] + repo
	newpath = path + ".new"
	Dir.chdir("draft-core") do
		system("../cleanscript.sh", path) or raise "script error"
	end
end


def pre_tag repo
	path = Prefixes[repo] + repo
	Dir.chdir(File.join("draft-core", path + ".new")) do
		system("git", "tag", "pre-monorepo-#{repo}") or raise "mv error" # tag last un-molested files
		system("git", "switch", "-c", "main") or raise "mv error" # switch off the archival branch
	end
end

def move_subfolder repo
	path = Prefixes[repo] + repo
	Dir.chdir(File.join("draft-core", path + ".new")) do
		raise "dir exists" if Dir.exist? repo
		FileUtils.mkdir(repo) or raise "error"
		system("git", "mv", "-k", *Dir.children("."), repo) or raise "mv error"
		system("git", "commit", "-m", "Move #{path} to subdirectory for JNR 4.0 monorepo") or raise "commit failure"
	end
end


Mono = "output-mono"
def make_mono
	Dir.chdir("draft-core") do
		system("git", "clone", Entry+".new", Mono) or raise "script error"
		Dir.chdir Mono do
			((Includes + Maybe) - [Entry]).each do |repo|
				path = Prefixes[repo] + repo
				newpath = path + ".new"
				system("git", "remote", "add", repo, File.join("..", newpath)) or raise "script error"
				system("git", "fetch", repo) or raise "script error"
				system("git", "merge", "#{repo}/main", "--allow-unrelated-histories", "-m", "Merge #{path} into monorepo") or raise "script error"
			end

			# create all remote branches
			list, status = Open3.capture2("git", "for-each-ref", "--format=%(refname:short)", "refs/remotes/")
			raise "script error" unless status.success?
			list.each_line do |ref|
				ref.strip!
				next unless ref.include? "/" # HEAD revisions
				next if ref.include? "/main" # what we just merged
				system("git", "branch", "--track", ref.split("/")[1..].join("/"), ref) or raise "script error"
			end
		end
	end
end

goods = (Includes + Maybe) - Bads

# first clone
(Includes + Maybe + Excludes).each do |repo|
#repo = "posix"
	clone repo
	clone_clean repo
	fsck repo
end
puts "    ============ ALL CLONES =========="


back_check
goods.each { rewrite_good _1 }
Bads.each { rewrite_bad _1 }

puts "    ============ ALL rewritten =========="

pre_tag Entry
((Includes + Maybe) - [Entry]).each do |repo|
	pre_tag repo
	move_subfolder(repo)
end

# entry cleanup
Dir.chdir(File.join("draft-core", Entry + ".new")) { system("../../base-cleanup.sh") or raise "entry error" }

puts "    ============ moving ready =========="

make_mono

# ((Includes + Maybe).sort + Excludes).sort.map do |repo|
# 	path = Prefixes[repo] + repo
# 	if Excludes.include? repo
# 		puts "|`#{path}`|Not merged| - |"
# 	else
# 		puts "|`#{path}`|`jnr-core/#{repo}`|#{Bads.include?(repo) ? "re-written" : "kept"}|"
# 	end
# end
