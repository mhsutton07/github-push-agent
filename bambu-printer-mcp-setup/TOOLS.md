# MCP tools provided by `@rowbotik/bambu-printer-mcp`

Once the server is wired into your MCP client, these tools are available.
You don't call them directly — you ask the client in natural language and it
picks the right tool.

## Printer control
- `get_printer_status` — temps, progress, layer, state
- `get_printer_filaments` — AMS / external spool inventory
- `list_printer_files` — files on the printer (via FTPS)
- `upload_file`, `upload_gcode` — send files to the printer
- `delete_printer_file`
- `start_print_job`, `cancel_print`, `pause_print`, `resume_print`
- `skip_objects` — skip objects mid multi-object print
- `set_temperature`, `set_fan_speed`, `set_light`, `set_print_speed`,
  `set_airduct_mode`
- `set_ams_drying` — heated AMS drying control
- `reread_ams_rfid`, `clear_hms_errors`
- `camera_snapshot` — chamber camera still (needs ffmpeg on X1/H2)

## Printing (3MF)
- `print_3mf` — upload + start a `.gcode.3mf`, with plate selection
- `resolve_3mf_ams_slots` — match the file's filaments to your AMS slots
- `list_3mf_plate_objects` — inspect plates/objects in a 3MF
- `print_collar_charm` — example/helper print

## Slicing (requires BambuStudio)
- `slice_stl` — slice an STL to printable `.gcode.3mf`
- `slice_with_template`, `list_templates`, `save_template`
- `get_slice_settings`

## STL manipulation
- `get_stl_info`, `scale_stl`, `rotate_stl`, `extend_stl_base`,
  `merge_vertices`, `center_model`, `lay_flat`

## Advanced
- `blender_mcp_edit_model` — bridge to Blender MCP for complex mesh edits

> Tool names are from the upstream README and may evolve. Check
> <https://github.com/DMontgomery40/bambu-printer-mcp> for the current set.
