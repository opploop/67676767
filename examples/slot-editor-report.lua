-- Standalone UI fixture. The records and status transitions are sample data.
return function(Rayfield)
    local window = Rayfield:CreateWindow({
        name = "Slot editor and execution report",
        locale = "en",
        searchScope = "all",
        configuration = { autoLoad = false, autoSave = false },
    })
    local editorTab = window:CreateTab({ name = "Slot editor", icon = "lucide:sliders-horizontal" })
    local slots, items, saved = {}, {}, {}
    for index = 1, 6 do
        local id = "slot-" .. index
        local name = "Slot " .. index
        saved[id] = { limit = index, start = 0, cutoff = 4, target = "First", enabled = true }
        slots[index] = { id = id, name = name }
        items[index] = { id = id, name = name, values = saved[id] }
    end
    local priorities = editorTab:CreateReorderList({ name = "Priority", items = slots, rich = true })
    local editor = editorTab:CreateItemDetails({
        name = "Edit slot",
        items = items,
        source = priorities,
        editor = {
            fields = {
                { key = "limit", label = "Maximum count", kind = "number", min = 1, max = 20, integer = true },
                { key = "start", label = "Start step", kind = "number", min = 0, max = 99, integer = true },
                { key = "cutoff", label = "Limit", kind = "number", min = 0, max = 10, integer = true },
                { key = "target", label = "Target policy", kind = "choice", options = { "First", "Last", "Nearest" } },
                { key = "enabled", label = "Optional actions enabled", kind = "boolean" },
            },
            onApply = function(id, patch)
                for key, value in patch do
                    saved[id][key] = value
                end
                return true
            end,
        },
    })
    priorities:SelectItem("slot-1")

    local reportTab = window:CreateTab({ name = "Execution report", icon = "lucide:clipboard-list" })
    local statuses = { "Waiting", "Running", "Executed", "Missed", "Failed", "Interrupted", "Cancelled" }
    local rows, records, details = {}, {}, {}
    local function detail(row)
        return {
            id = row.id,
            name = ("#%d · %s"):format(row.index, row.action),
            badges = { row.status },
            properties = {
                { label = "Item copy", value = row.copy },
                { label = "Recorded step", value = row.recordedStep },
                { label = "Recorded time", value = row.recordedTime },
                { label = "Requested step", value = row.requestedStep },
                { label = "Requested time", value = row.requestedTime },
                { label = "Reason", value = row.reason },
            },
        }
    end
    for index = 1, 42 do
        local row = {
            id = "event-" .. index,
            index = index,
            action = if index % 2 == 0 then "Update" else "Create",
            copy = ("Item %d"):format(index),
            recordedStep = index,
            recordedTime = ("%ds"):format(index * 2),
            requestedStep = index + 1,
            requestedTime = ("%ds"):format(index * 2 + 1),
            status = statuses[(index - 1) % #statuses + 1],
            reason = "Sample event",
        }
        rows[index], records[row.id], details[index] = row, row, detail(row)
    end
    local report = reportTab:CreateTable({
        name = "Run events",
        rowKey = "id",
        rows = rows,
        sortBy = "index",
        columns = {
            { key = "index", title = "#", width = 0.14 },
            { key = "action", title = "Action" },
            { key = "status", title = "Status", sortOrder = statuses },
        },
    })
    local inspector = reportTab:CreateItemDetails({ name = "Event details", items = details, source = report })
    report:SelectRow("event-1")
    reportTab:CreateButton({
        name = "Update selected sample event",
        callback = function()
            local selected = report:GetSelectedRow()
            if not selected then
                return
            end
            local record = records[selected.id]
            record.status = if record.status == "Executed" then "Waiting" else "Executed"
            record.reason = "Sample status updated"
            report:UpsertRows({ { id = record.id, status = record.status, reason = record.reason } })
            inspector:Upsert(detail(record))
        end,
    })
    return { window = window, editor = editor, priorities = priorities, report = report, inspector = inspector }
end
