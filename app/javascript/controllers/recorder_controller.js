import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["toggleButton", "timer", "status", "fileInput", "form"]

  connect() {
    this.mediaRecorder = null
    this.chunks = []
    this.seconds = 0
    this.timerInterval = null
    this.timerTarget.style.display = "none"
    this.statusTarget.textContent = ""
    this._setState("idle")
    this.formTarget.addEventListener("turbo:submit-end", () => this._reset())
  }

  toggle() {
    if (this.mediaRecorder?.state === "recording") {
      this.stop()
    } else {
      this.record()
    }
  }

  async record() {
    try {
      const stream = await navigator.mediaDevices.getUserMedia({ audio: true })
      this.chunks = []
      this.mediaRecorder = new MediaRecorder(stream)

      this.mediaRecorder.ondataavailable = (e) => {
        if (e.data.size > 0) this.chunks.push(e.data)
      }

      this.mediaRecorder.onstop = () => {
        stream.getTracks().forEach(t => t.stop())
        const blob = new Blob(this.chunks, { type: "audio/webm" })
        const file = new File([blob], `gravacao_${Date.now()}.webm`, { type: "audio/webm" })
        const dt = new DataTransfer()
        dt.items.add(file)
        this.fileInputTarget.files = dt.files
        this.statusTarget.textContent = "Enviando para transcrição…"
        this.formTarget.requestSubmit()
      }

      this.mediaRecorder.start()
      this._startTimer()
      this._setState("recording")
    } catch (err) {
      console.error(err)
      alert("Não foi possível acessar o microfone. Verifique as permissões do navegador.")
    }
  }

  stop() {
    if (this.mediaRecorder?.state !== "inactive") {
      this.mediaRecorder.stop()
    }
    this._stopTimer()
    this._setState("processing")
  }

  _setState(state) {
    const btn = this.toggleButtonTarget
    if (state === "idle") {
      btn.innerHTML = `<svg style="width:10px;height:10px;flex-shrink:0" fill="currentColor" viewBox="0 0 24 24"><circle cx="12" cy="12" r="8"/></svg> Gravar sessão`
      btn.style.cssText = "background:#ef4444;color:#fff;display:inline-flex;align-items:center;gap:8px;font-size:0.75rem;font-weight:500;padding:6px 12px;border-radius:8px;border:none;cursor:pointer;white-space:nowrap"
      btn.disabled = false
    } else if (state === "recording") {
      btn.innerHTML = `<svg style="width:10px;height:10px;flex-shrink:0" fill="currentColor" viewBox="0 0 24 24"><rect x="4" y="4" width="16" height="16" rx="2"/></svg> Parar gravação`
      btn.style.cssText = "background:#374151;color:#fff;display:inline-flex;align-items:center;gap:8px;font-size:0.75rem;font-weight:500;padding:6px 12px;border-radius:8px;border:none;cursor:pointer;white-space:nowrap"
      btn.disabled = false
    } else if (state === "processing") {
      btn.innerHTML = `Processando…`
      btn.style.cssText = "background:#d1d5db;color:#6b7280;display:inline-flex;align-items:center;gap:8px;font-size:0.75rem;font-weight:500;padding:6px 12px;border-radius:8px;border:none;cursor:not-allowed;white-space:nowrap"
      btn.disabled = true
    }
  }

  _startTimer() {
    this.seconds = 0
    this._updateTimer()
    this.timerTarget.style.display = "inline"
    this.timerInterval = setInterval(() => { this.seconds++; this._updateTimer() }, 1000)
  }

  _stopTimer() {
    clearInterval(this.timerInterval)
    this.timerInterval = null
    this.timerTarget.style.display = "none"
  }

  _updateTimer() {
    const m = String(Math.floor(this.seconds / 60)).padStart(2, "0")
    const s = String(this.seconds % 60).padStart(2, "0")
    this.timerTarget.textContent = `${m}:${s}`
  }

  _reset() {
    this._setState("idle")
    this.timerTarget.style.display = "none"
    this.timerTarget.textContent = "00:00"
    this.statusTarget.textContent = ""
    this.fileInputTarget.value = ""
  }

  disconnect() {
    this._stopTimer()
    if (this.mediaRecorder?.state !== "inactive") this.mediaRecorder?.stop()
  }
}

