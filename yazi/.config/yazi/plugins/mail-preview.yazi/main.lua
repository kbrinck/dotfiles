local M = {}

local function fail(job, message)
    ya.preview_widget(
        job,
        ui.Text(message):area(job.area)
    )
end

function M:peek(job)
    local child, err = Command("mail-preview")
        :arg(tostring(job.file.path))
        :stdout(Command.PIPED)
        :stderr(Command.PIPED)
        :spawn()

    if not child then
        return fail(job, "mail-preview: " .. tostring(err))
    end

    local lines = {}
    local errors = {}

    local limit = job.area.h
    local i = 0

    repeat
        local line, event = child:read_line()

        if event == 1 then
            errors[#errors + 1] = line
        elseif event ~= 0 then
            break
        else
            i = i + 1

            if i > job.skip then
                lines[#lines + 1] = line
            end
        end

    until i >= job.skip + limit

    child:start_kill()

    if #errors > 0 then
        return fail(
            job,
            table.concat(errors, "")
        )
    end

    ya.preview_widget(
        job,
        ui.Text(table.concat(lines, ""))
            :area(job.area)
    )
end

function M:seek(job)
    self:peek(job)
end

return M
