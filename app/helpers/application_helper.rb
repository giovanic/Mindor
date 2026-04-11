module ApplicationHelper
  def nav_link_to(label, path, icon:)
    active = current_page?(path) || request.path.start_with?(path.split("?").first)
    css = active ? "bg-teal-500/10 text-teal-400 font-semibold" : "text-slate-400 hover:bg-slate-800 hover:text-white"

    link_to path, class: "flex items-center gap-3 px-3 py-2.5 rounded-xl text-sm transition-colors #{css}" do
      concat(nav_icon(icon))
      concat(tag.span(label))
    end
  end

  def appointment_status_badge(status)
    {
      "scheduled"  => "bg-blue-100 text-blue-700",
      "confirmed"  => "bg-green-100 text-green-700",
      "completed"  => "bg-gray-100 text-gray-600",
      "cancelled"  => "bg-red-100 text-red-600",
      "no_show"    => "bg-amber-100 text-amber-700"
    }.fetch(status.to_s, "bg-gray-100 text-gray-600")
  end

  def payment_status_badge(status)
    {
      "pending"     => "bg-amber-100 text-amber-700",
      "approved"    => "bg-green-100 text-green-700",
      "in_process"  => "bg-blue-100 text-blue-700",
      "rejected"    => "bg-red-100 text-red-600",
      "refunded"    => "bg-purple-100 text-purple-700",
      "cancelled"   => "bg-gray-100 text-gray-600"
    }.fetch(status.to_s, "bg-gray-100 text-gray-600")
  end

  def recording_status_badge(status)
    {
      "pending"      => "bg-gray-100 text-gray-500",
      "transcribing" => "bg-blue-100 text-blue-600",
      "summarizing"  => "bg-indigo-100 text-indigo-600",
      "completed"    => "bg-green-100 text-green-700",
      "failed"       => "bg-red-100 text-red-600"
    }.fetch(status.to_s, "bg-gray-100 text-gray-500")
  end

  private

  def nav_icon(icon)
    paths = {
      "home"     => "M3 12l2-2m0 0l7-7 7 7M5 10v10a1 1 0 001 1h3m10-11l2 2m-2-2v10a1 1 0 01-1 1h-3m-6 0a1 1 0 001-1v-4a1 1 0 011-1h2a1 1 0 011 1v4a1 1 0 001 1m-6 0h6",
      "users"    => "M17 20h5v-2a3 3 0 00-5.356-1.857M17 20H7m10 0v-2c0-.656-.126-1.283-.356-1.857M7 20H2v-2a3 3 0 015.356-1.857M7 20v-2c0-.656.126-1.283.356-1.857m0 0a5.002 5.002 0 019.288 0M15 7a3 3 0 11-6 0 3 3 0 016 0z",
      "calendar" => "M8 7V3m8 4V3m-9 8h10M5 21h14a2 2 0 002-2V7a2 2 0 00-2-2H5a2 2 0 00-2 2v12a2 2 0 002 2z",
      "clock"    => "M12 8v4l3 3m6-3a9 9 0 11-18 0 9 9 0 0118 0z"
    }

    tag.svg(class: "w-4 h-4 flex-shrink-0", fill: "none", stroke: "currentColor", viewBox: "0 0 24 24") do
      tag.path(stroke_linecap: "round", stroke_linejoin: "round", stroke_width: "2", d: paths[icon] || "")
    end
  end
end
