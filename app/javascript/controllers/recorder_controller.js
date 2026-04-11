import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["recordButton", "stopButton", "timer", "status", "fileInput", "form"]

  connect() {
    this.mediaRecorder = null
    this.chunks = []
    this.seconds = 0
    this.timerInterval = null
    // Reset UI state (handles Turbo cache restore where DOM may be in "recording" state)
    this.stopButtonTarget.style.display = "none"
    this.timerTarget.style.display = "none"
    this.recordButtonTarget.style.display = ""
    this.statusTarget.textContent = ""
    this.formTarget.addEventListener("turbo:submit-end", () => this._reset())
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
      this._setRecording()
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
    this._setProcessing()
  }

  _startTimer() {
    this.seconds = 0
    this._updateTimer()
    this.timerInterval = setInterval(() => { this.seconds++; this._updateTimer() }, 1000)
  }

  _stopTimer() {
    clearInterval(this.timerInterval)
    this.timerInterval = null
  }

  _updateTimer() {
    const m = String(Math.floor(this.seconds / 60)).padStart(2, "0")
    const s = String(this.seconds % 60).padStart(2, "0")
    this.timerTarget.textContent = `${m}:${s}`
  }

  _setRecording() {
    this.recordButtonTarget.style.display = "none"
    this.stopButtonTarget.style.display = ""
    this.timerTarget.style.display = ""
    this.statusTarget.textContent = "Gravando…"
  }

  _setProcessing() {
    this.stopButtonTarget.style.display = "none"
    this.timerTarget.style.display = "none"
    this.statusTarget.textContent = "Processando…"
  }

  _reset() {
    this.recordButtonTarget.style.display = ""
    this.stopButtonTarget.style.display = "none"
    this.timerTarget.style.display = "none"
    this.statusTarget.textContent = ""
    this.fileInputTarget.value = ""
  }

  disconnect() {
    this._stopTimer()
    if (this.mediaRecorder?.state !== "inactive") this.mediaRecorder?.stop()
  }
}
