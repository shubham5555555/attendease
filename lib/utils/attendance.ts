import type { AttendanceRecord, AttendanceStats } from "../types"

export function calculateTotalHours(punchIn: string, punchOut: string): number {
  const start = new Date(punchIn)
  const end = new Date(punchOut)
  const diff = end.getTime() - start.getTime()
  return Math.round((diff / (1000 * 60 * 60)) * 100) / 100
}

export function determineStatus(punchInTime: string): "present" | "late" | "half-day" {
  const punchIn = new Date(punchInTime)
  const hours = punchIn.getHours()
  const minutes = punchIn.getMinutes()

  // Late if after 9:15 AM
  if (hours > 9 || (hours === 9 && minutes > 15)) {
    return "late"
  }

  return "present"
}

export function formatTime(dateString: string): string {
  const date = new Date(dateString)
  return date.toLocaleTimeString("en-US", {
    hour: "2-digit",
    minute: "2-digit",
    hour12: true,
  })
}

export function formatDate(dateString: string): string {
  const date = new Date(dateString)
  return date.toLocaleDateString("en-US", {
    month: "short",
    day: "numeric",
    year: "numeric",
  })
}

export function calculateAttendanceStats(records: AttendanceRecord[], totalEmployees: number): AttendanceStats {
  const today = new Date().toISOString().split("T")[0]
  const todayRecords = records.filter((r) => r.date === today)

  const presentToday = todayRecords.filter((r) => r.status === "present" || r.status === "late").length
  const lateToday = todayRecords.filter((r) => r.status === "late").length
  const absentToday = totalEmployees - presentToday

  const recordsWithHours = records.filter((r) => r.totalHours)
  const averageWorkHours =
    recordsWithHours.length > 0
      ? recordsWithHours.reduce((sum, r) => sum + (r.totalHours || 0), 0) / recordsWithHours.length
      : 0

  const attendanceRate = totalEmployees > 0 ? (presentToday / totalEmployees) * 100 : 0

  return {
    totalEmployees,
    presentToday,
    absentToday,
    lateToday,
    averageWorkHours: Math.round(averageWorkHours * 100) / 100,
    attendanceRate: Math.round(attendanceRate * 100) / 100,
  }
}

export async function getCurrentLocation(): Promise<GeolocationCoordinates> {
  return new Promise((resolve, reject) => {
    if (!navigator.geolocation) {
      reject(new Error("Geolocation is not supported"))
      return
    }

    navigator.geolocation.getCurrentPosition(
      (position) => {
        resolve({
          latitude: position.coords.latitude,
          longitude: position.coords.longitude,
          accuracy: position.coords.accuracy,
        })
      },
      (error) => reject(error),
      { enableHighAccuracy: true, timeout: 10000, maximumAge: 0 },
    )
  })
}

export async function capturePhoto(): Promise<string> {
  return new Promise((resolve, reject) => {
    const video = document.createElement("video")
    const canvas = document.createElement("canvas")

    navigator.mediaDevices
      .getUserMedia({ video: { facingMode: "user" } })
      .then((stream) => {
        video.srcObject = stream
        video.play()

        video.onloadedmetadata = () => {
          canvas.width = video.videoWidth
          canvas.height = video.videoHeight

          setTimeout(() => {
            const context = canvas.getContext("2d")
            context?.drawImage(video, 0, 0)
            const photoData = canvas.toDataURL("image/jpeg")

            stream.getTracks().forEach((track) => track.stop())
            resolve(photoData)
          }, 1000)
        }
      })
      .catch(reject)
  })
}
