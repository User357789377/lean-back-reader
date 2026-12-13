-- Lean-Back Reader · Archive clipboard text to Apple Notes (ReaderLog / YYYY-MM-DD) and focus Safari reader tab

on run
	set clipText to ""
	try
		set clipText to do shell script "LC_ALL=en_US.UTF-8 pbpaste"
	on error
		display notification "剪贴板里没有文字 / Clipboard is empty" with title "Lean-Back Reader"
		return
	end try

	if clipText is "" then
		display notification "剪贴板是空的 / Clipboard is empty" with title "Lean-Back Reader"
		return
	end if

	set todayStr to do shell script "date '+%Y-%m-%d'"
	set timeStr to do shell script "date '+%H:%M:%S'"
	set safeHtml to my textToHtml(clipText)
	set entryHtml to "<hr><div><b>[" & todayStr & " " & timeStr & "]</b></div><div>" & safeHtml & "</div><br>"

	tell application "Notes"
		set targetFolder to missing value

		repeat with acc in accounts
			repeat with f in folders of acc
				if (name of f as text) is "ReaderLog" then
					set targetFolder to f
					exit repeat
				end if
			end repeat
			if targetFolder is not missing value then exit repeat
		end repeat

		if targetFolder is missing value then
			repeat with acc in accounts
				repeat with f in folders of acc
					if (name of f as text) contains "ReaderLog" then
						set targetFolder to f
						exit repeat
					end if
				end repeat
				if targetFolder is not missing value then exit repeat
			end repeat
		end if

		if targetFolder is missing value then
			set targetFolder to make new folder with properties {name:"ReaderLog"}
		end if

		set targetNote to missing value
		repeat with n in notes of targetFolder
			if (name of n as text) is todayStr then
				set targetNote to n
				exit repeat
			end if
		end repeat

		if targetNote is missing value then
			set fullBody to "<h1>" & todayStr & "</h1>" & entryHtml
			make new note at targetFolder with properties {body:fullBody}
		else
			set existingBody to body of targetNote
			set body of targetNote to existingBody & entryHtml
		end if
	end tell

	set readerUrl to "file:///Applications/Lean-Back%20Reader.app/Contents/Resources/index.html"
	tell application "Safari"
		activate
		set foundTab to false
		repeat with w in windows
			repeat with t in tabs of w
				try
					if (URL of t as text) contains "Lean-Back" or (URL of t as text) contains "index.html" then
						set current tab of w to t
						set index of w to 1
						set foundTab to true
						exit repeat
					end if
				end try
			end repeat
			if foundTab then exit repeat
		end repeat
		if not foundTab then
			open location readerUrl
		end if
	end tell

	display notification "Saved to Notes: ReaderLog / " & todayStr with title "Lean-Back Reader"
end run

on textToHtml(rawText)
	set s to my replaceText(rawText, "&", "&amp;")
	set s to my replaceText(s, "<", "&lt;")
	set s to my replaceText(s, ">", "&gt;")
	set s to my replaceText(s, return & linefeed, "<br>")
	set s to my replaceText(s, linefeed, "<br>")
	set s to my replaceText(s, return, "<br>")
	return s
end textToHtml

on replaceText(theText, searchStr, replaceStr)
	set oldDelims to AppleScript's text item delimiters
	set AppleScript's text item delimiters to searchStr
	set textItems to text items of theText
	set AppleScript's text item delimiters to replaceStr
	set newText to textItems as text
	set AppleScript's text item delimiters to oldDelims
	return newText
end replaceText
